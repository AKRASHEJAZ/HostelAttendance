class StudentRecord {
  const StudentRecord({
    this.id,
    required this.name,
    required this.registrationNo,
    this.phone,
    this.isActive = true,
    this.createdAt,
  });

  final int? id;
  final String name;
  final String registrationNo;
  final String? phone;
  final bool isActive;
  final DateTime? createdAt;

  StudentRecord copyWith({
    int? id,
    String? name,
    String? registrationNo,
    String? phone,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return StudentRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      registrationNo: registrationNo ?? this.registrationNo,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory StudentRecord.fromMap(Map<String, Object?> map) {
    return StudentRecord(
      id: map['id'] as int?,
      name: map['name'] as String,
      registrationNo: map['registration_no'] as String,
      phone: map['phone'] as String?,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'registration_no': registrationNo.trim(),
      'phone': phone?.trim(),
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
