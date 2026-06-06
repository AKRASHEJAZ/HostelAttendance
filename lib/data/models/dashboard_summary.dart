class DashboardSummary {
  const DashboardSummary({
    required this.totalRooms,
    required this.totalStudents,
    required this.assignedStudents,
    required this.outPassCount,
    required this.presentCount,
    required this.absentCount,
    required this.leaveCount,
  });

  final int totalRooms;
  final int totalStudents;
  final int assignedStudents;
  final int outPassCount;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
}
