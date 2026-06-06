import 'package:flutter/foundation.dart';

import '../../../data/models/attendance_status.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/room_repository.dart';
import '../models/attendance_room_list_item.dart';

class AttendanceRoomsController extends ChangeNotifier {
  AttendanceRoomsController(this._attendanceRepository, this._roomRepository);

  final AttendanceRepository _attendanceRepository;
  final RoomRepository _roomRepository;

  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedDate = _normalizeDate(DateTime.now());
  List<AttendanceRoomListItem> _rooms = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;
  List<AttendanceRoomListItem> get rooms => _rooms;
  bool get hasRooms => _rooms.isNotEmpty;

  Future<void> loadRooms({DateTime? date}) async {
    _isLoading = true;
    _errorMessage = null;
    if (date != null) {
      _selectedDate = _normalizeDate(date);
    }
    notifyListeners();

    try {
      final rooms = await _roomRepository.getRooms();
      final attendanceRecords =
          await _attendanceRepository.getAttendanceByDate(_selectedDate);

      final roomItems = <AttendanceRoomListItem>[];

      for (final room in rooms) {
        if (room.id == null) {
          continue;
        }

        final students = await _attendanceRepository.getStudentsForRoomOnDate(
          roomId: room.id!,
          date: _selectedDate,
        );

        if (students.isEmpty) {
          continue;
        }

        final roomRecords = attendanceRecords
            .where((record) => record.roomId == room.id)
            .toList();

        roomItems.add(
          AttendanceRoomListItem(
            roomId: room.id!,
            roomName: room.name,
            totalStudents: students.length,
            markedStudents: roomRecords.length,
            presentCount: roomRecords
                .where((record) => record.status == AttendanceStatus.present)
                .length,
            absentCount: roomRecords
                .where((record) => record.status == AttendanceStatus.absent)
                .length,
            leaveCount: roomRecords
                .where((record) => record.status == AttendanceStatus.leave)
                .length,
          ),
        );
      }

      _rooms = roomItems;
    } catch (_) {
      _errorMessage = 'Unable to load rooms for attendance right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
