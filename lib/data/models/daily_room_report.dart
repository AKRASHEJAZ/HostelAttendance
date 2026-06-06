import 'attendance_status.dart';

class DailyRoomReportSection {
  const DailyRoomReportSection({
    required this.roomId,
    required this.roomName,
    required this.students,
  });

  final int roomId;
  final String roomName;
  final List<DailyRoomReportStudent> students;

  int get totalStudents => students.length;
}

class DailyRoomReportStudent {
  const DailyRoomReportStudent({
    required this.studentId,
    required this.studentName,
    required this.registrationNo,
    required this.status,
  });

  final int studentId;
  final String studentName;
  final String registrationNo;
  final AttendanceStatus status;
}
