class StudentListItem {
  const StudentListItem({
    required this.id,
    required this.name,
    required this.registrationNo,
    this.phone,
    required this.isActive,
    this.activeRoomId,
    this.activeRoomName,
    this.assignmentStartDate,
  });

  final int id;
  final String name;
  final String registrationNo;
  final String? phone;
  final bool isActive;
  final int? activeRoomId;
  final String? activeRoomName;
  final DateTime? assignmentStartDate;

  bool get hasActiveRoom => activeRoomId != null && activeRoomName != null;
}
