import 'attendance_status.dart';

class AttendanceEntryInput {
  const AttendanceEntryInput({
    required this.studentId,
    required this.status,
    this.note,
  });

  final int studentId;
  final AttendanceStatus status;
  final String? note;
}
