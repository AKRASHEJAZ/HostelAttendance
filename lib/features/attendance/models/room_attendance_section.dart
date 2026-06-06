import 'attendance_student_state.dart';

class RoomAttendanceSection {
  const RoomAttendanceSection({
    required this.roomId,
    required this.roomName,
    required this.students,
  });

  final int roomId;
  final String roomName;
  final List<AttendanceStudentState> students;

  bool get hasStudents => students.isNotEmpty;
  int get totalStudents => students.length;
}
