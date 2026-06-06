class RoomAttendanceStudent {
  const RoomAttendanceStudent({
    required this.studentId,
    required this.studentName,
    required this.registrationNo,
    required this.roomId,
    required this.roomName,
    this.activeOutPassId,
    this.activeOutPassReason,
    this.activeOutPassOutTime,
  });

  final int studentId;
  final String studentName;
  final String registrationNo;
  final int roomId;
  final String roomName;
  final int? activeOutPassId;
  final String? activeOutPassReason;
  final DateTime? activeOutPassOutTime;

  bool get hasActiveOutPass =>
      activeOutPassId != null &&
      activeOutPassReason != null &&
      activeOutPassOutTime != null;
}
