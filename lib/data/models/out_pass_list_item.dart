class OutPassListItem {
  const OutPassListItem({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.registrationNo,
    this.roomName,
    required this.reason,
    required this.outTime,
    this.expectedReturnTime,
    this.returnedTime,
    this.note,
  });

  final int id;
  final int studentId;
  final String studentName;
  final String registrationNo;
  final String? roomName;
  final String reason;
  final DateTime outTime;
  final DateTime? expectedReturnTime;
  final DateTime? returnedTime;
  final String? note;

  bool get isActive => returnedTime == null;
}
