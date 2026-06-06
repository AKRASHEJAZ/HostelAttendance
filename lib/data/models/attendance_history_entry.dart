import 'attendance_status.dart';

class AttendanceHistoryEntry {
  const AttendanceHistoryEntry({
    required this.recordId,
    required this.studentId,
    required this.studentName,
    required this.registrationNo,
    required this.roomId,
    required this.roomName,
    required this.date,
    required this.status,
    required this.markedAt,
    this.note,
  });

  final int recordId;
  final int studentId;
  final String studentName;
  final String registrationNo;
  final int roomId;
  final String roomName;
  final DateTime date;
  final AttendanceStatus status;
  final DateTime markedAt;
  final String? note;
}
