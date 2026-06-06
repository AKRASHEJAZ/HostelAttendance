import 'attendance_status.dart';

class StudentPeriodReport {
  const StudentPeriodReport({
    required this.studentId,
    required this.studentName,
    required this.registrationNo,
    required this.dateFrom,
    required this.dateTo,
    required this.entries,
  });

  final int studentId;
  final String studentName;
  final String registrationNo;
  final DateTime dateFrom;
  final DateTime dateTo;
  final List<StudentPeriodReportEntry> entries;

  int get presentCount =>
      entries.where((entry) => entry.status == AttendanceStatus.present).length;
  int get absentCount =>
      entries.where((entry) => entry.status == AttendanceStatus.absent).length;
  int get leaveCount =>
      entries.where((entry) => entry.status == AttendanceStatus.leave).length;
}

class StudentPeriodReportEntry {
  const StudentPeriodReportEntry({
    required this.date,
    required this.roomName,
    required this.status,
  });

  final DateTime date;
  final String roomName;
  final AttendanceStatus status;
}
