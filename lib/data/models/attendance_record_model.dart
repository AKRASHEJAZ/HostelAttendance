import 'attendance_status.dart';

class AttendanceRecordModel {
  const AttendanceRecordModel({
    this.id,
    required this.studentId,
    required this.roomId,
    required this.date,
    required this.status,
    this.markedAt,
    this.note,
  });

  final int? id;
  final int studentId;
  final int roomId;
  final DateTime date;
  final AttendanceStatus status;
  final DateTime? markedAt;
  final String? note;

  factory AttendanceRecordModel.fromMap(Map<String, Object?> map) {
    return AttendanceRecordModel(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      roomId: map['room_id'] as int,
      date: DateTime.parse(map['date'] as String),
      status: AttendanceStatus.values.byName(map['status'] as String),
      markedAt: map['marked_at'] == null
          ? null
          : DateTime.parse(map['marked_at'] as String),
      note: map['note'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'room_id': roomId,
      'date': date.toIso8601String(),
      'status': status.name,
      'marked_at': markedAt?.toIso8601String(),
      'note': note?.trim(),
    };
  }
}
