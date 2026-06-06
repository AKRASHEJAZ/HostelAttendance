class RoomAssignmentRecord {
  const RoomAssignmentRecord({
    this.id,
    required this.studentId,
    required this.roomId,
    required this.startDate,
    this.endDate,
    this.createdAt,
  });

  final int? id;
  final int studentId;
  final int roomId;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? createdAt;

  factory RoomAssignmentRecord.fromMap(Map<String, Object?> map) {
    return RoomAssignmentRecord(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      roomId: map['room_id'] as int,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: map['end_date'] == null
          ? null
          : DateTime.parse(map['end_date'] as String),
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'room_id': roomId,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
