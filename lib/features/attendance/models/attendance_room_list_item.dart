class AttendanceRoomListItem {
  const AttendanceRoomListItem({
    required this.roomId,
    required this.roomName,
    required this.totalStudents,
    required this.markedStudents,
    required this.presentCount,
    required this.absentCount,
    required this.leaveCount,
  });

  final int roomId;
  final String roomName;
  final int totalStudents;
  final int markedStudents;
  final int presentCount;
  final int absentCount;
  final int leaveCount;

  bool get isFullyMarked => totalStudents > 0 && markedStudents >= totalStudents;
}
