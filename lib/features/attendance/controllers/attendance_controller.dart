import 'package:flutter/foundation.dart';

import '../../../data/models/attendance_entry_input.dart';
import '../../../data/models/attendance_record_model.dart';
import '../../../data/models/attendance_status.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/room_repository.dart';
import '../models/attendance_student_state.dart';
import '../models/room_attendance_section.dart';

class AttendanceController extends ChangeNotifier {
  AttendanceController(this._attendanceRepository, this._roomRepository);

  final AttendanceRepository _attendanceRepository;
  final RoomRepository _roomRepository;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  DateTime _selectedDate = _normalizeDate(DateTime.now());
  List<RoomAttendanceSection> _sections = const [];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;
  List<RoomAttendanceSection> get sections => _sections;
  bool get hasSections => _sections.isNotEmpty;

  int get totalStudents =>
      _sections.fold(0, (total, section) => total + section.totalStudents);

  int get presentCount => _countStatus(AttendanceStatus.present);
  int get absentCount => _countStatus(AttendanceStatus.absent);
  int get leaveCount => _countStatus(AttendanceStatus.leave);

  Future<void> loadAttendance({DateTime? date}) async {
    _isLoading = true;
    _errorMessage = null;
    if (date != null) {
      _selectedDate = _normalizeDate(date);
    }
    notifyListeners();

    try {
      final rooms = await _roomRepository.getRooms();
      final existingRecords = await _attendanceRepository.getAttendanceByDate(
        _selectedDate,
      );
      final recordMap = <int, AttendanceRecordModel>{
        for (final record in existingRecords) record.studentId: record,
      };

      final sections = <RoomAttendanceSection>[];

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

        sections.add(
          RoomAttendanceSection(
            roomId: room.id!,
            roomName: room.name,
            students: students
                .map(
                  (student) => AttendanceStudentState(
                    student: student,
                    status:
                        recordMap[student.studentId]?.status ?? AttendanceStatus.present,
                  ),
                )
                .toList(),
          ),
        );
      }

      _sections = sections;
    } catch (_) {
      _errorMessage = 'Unable to load attendance right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateStudentStatus({
    required int roomId,
    required int studentId,
    required AttendanceStatus status,
  }) {
    _sections = _sections.map((section) {
      if (section.roomId != roomId) {
        return section;
      }

      return RoomAttendanceSection(
        roomId: section.roomId,
        roomName: section.roomName,
        students: section.students
            .map(
              (student) => student.student.studentId == studentId
                  ? student.copyWith(status: status)
                  : student,
            )
            .toList(),
      );
    }).toList();

    notifyListeners();
  }

  Future<bool> saveAttendance() async {
    if (_sections.isEmpty) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      for (final section in _sections) {
        await _attendanceRepository.saveDailyAttendance(
          roomId: section.roomId,
          date: _selectedDate,
          records: section.students
              .map(
                (student) => AttendanceEntryInput(
                  studentId: student.student.studentId,
                  status: student.status,
                ),
              )
              .toList(),
        );
      }

      await loadAttendance(date: _selectedDate);
      return true;
    } catch (_) {
      _errorMessage = 'Unable to save attendance right now.';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  int _countStatus(AttendanceStatus status) {
    var count = 0;
    for (final section in _sections) {
      count += section.students.where((student) => student.status == status).length;
    }
    return count;
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
