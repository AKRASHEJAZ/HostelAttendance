class OutPassRecord {
  const OutPassRecord({
    this.id,
    required this.studentId,
    required this.reason,
    required this.outTime,
    this.expectedReturnTime,
    this.returnedTime,
    this.note,
    this.createdAt,
  });

  final int? id;
  final int studentId;
  final String reason;
  final DateTime outTime;
  final DateTime? expectedReturnTime;
  final DateTime? returnedTime;
  final String? note;
  final DateTime? createdAt;

  bool get isActive => returnedTime == null;

  factory OutPassRecord.fromMap(Map<String, Object?> map) {
    return OutPassRecord(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      reason: map['reason'] as String,
      outTime: DateTime.parse(map['out_time'] as String),
      expectedReturnTime: map['expected_return_time'] == null
          ? null
          : DateTime.parse(map['expected_return_time'] as String),
      returnedTime: map['returned_time'] == null
          ? null
          : DateTime.parse(map['returned_time'] as String),
      note: map['note'] as String?,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'reason': reason.trim(),
      'out_time': outTime.toIso8601String(),
      'expected_return_time': expectedReturnTime?.toIso8601String(),
      'returned_time': returnedTime?.toIso8601String(),
      'note': note?.trim(),
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
