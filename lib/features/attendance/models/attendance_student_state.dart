import '../../../data/models/attendance_status.dart';
import '../../../data/models/room_attendance_student.dart';

class AttendanceStudentState {
  const AttendanceStudentState({
    required this.student,
    required this.status,
  });

  final RoomAttendanceStudent student;
  final AttendanceStatus status;

  AttendanceStudentState copyWith({
    RoomAttendanceStudent? student,
    AttendanceStatus? status,
  }) {
    return AttendanceStudentState(
      student: student ?? this.student,
      status: status ?? this.status,
    );
  }
}
