import 'attendance_status.dart';

class AttendanceFilters {
  const AttendanceFilters({
    this.dateFrom,
    this.dateTo,
    this.roomId,
    this.studentId,
    this.status,
  });

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final int? roomId;
  final int? studentId;
  final AttendanceStatus? status;
}
