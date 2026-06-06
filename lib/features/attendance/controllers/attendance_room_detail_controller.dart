import 'package:flutter/foundation.dart';

import '../../../core/services/app_notification_service.dart';
import '../../../data/models/attendance_entry_input.dart';
import '../../../data/models/attendance_record_model.dart';
import '../../../data/models/attendance_status.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../models/attendance_student_state.dart';

class AttendanceRoomDetailController extends ChangeNotifier {
  AttendanceRoomDetailController(
    this._attendanceRepository, {
    required this.roomId,
    required this.roomName,
    required this.selectedDate,
  });

  final AttendanceRepository _attendanceRepository;
  final int roomId;
  final String roomName;
  final DateTime selectedDate;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  List<AttendanceStudentState> _students = const [];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  List<AttendanceStudentState> get students => _students;
  bool get hasStudents => _students.isNotEmpty;

  int get totalStudents => _students.length;
  int get presentCount =>
      _students.where((student) => student.status == AttendanceStatus.present).length;
  int get absentCount =>
      _students.where((student) => student.status == AttendanceStatus.absent).length;
  int get leaveCount =>
      _students.where((student) => student.status == AttendanceStatus.leave).length;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final roomStudents = await _attendanceRepository.getStudentsForRoomOnDate(
        roomId: roomId,
        date: selectedDate,
      );
      final existingRecords = await _attendanceRepository.getAttendanceByDate(
        selectedDate,
      );
      final roomRecords = <int, AttendanceRecordModel>{
        for (final record in existingRecords.where((record) => record.roomId == roomId))
          record.studentId: record,
      };

      _students = roomStudents
          .map(
            (student) => AttendanceStudentState(
              student: student,
              status:
                  roomRecords[student.studentId]?.status ??
                  (student.hasActiveOutPass
                      ? AttendanceStatus.leave
                      : AttendanceStatus.present),
            ),
          )
          .toList();
    } catch (_) {
      _errorMessage = 'Unable to load room attendance right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateStatus({
    required int studentId,
    required AttendanceStatus status,
  }) {
    _students = _students
        .map(
          (student) => student.student.studentId == studentId
              ? student.copyWith(status: status)
              : student,
        )
        .toList();
    notifyListeners();
  }

  Future<bool> save() async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _attendanceRepository.saveDailyAttendance(
        roomId: roomId,
        date: selectedDate,
        records: _students
            .map(
              (student) => AttendanceEntryInput(
                studentId: student.student.studentId,
                status: student.status,
              ),
            )
            .toList(),
      );
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await load();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to save room attendance right now.';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
