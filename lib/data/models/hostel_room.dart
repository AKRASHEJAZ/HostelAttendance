class HostelRoom {
  const HostelRoom({
    this.id,
    required this.name,
    this.floor,
    required this.capacity,
    this.createdAt,
  });

  final int? id;
  final String name;
  final int? floor;
  final int capacity;
  final DateTime? createdAt;

  HostelRoom copyWith({
    int? id,
    String? name,
    int? floor,
    int? capacity,
    DateTime? createdAt,
  }) {
    return HostelRoom(
      id: id ?? this.id,
      name: name ?? this.name,
      floor: floor ?? this.floor,
      capacity: capacity ?? this.capacity,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory HostelRoom.fromMap(Map<String, Object?> map) {
    return HostelRoom(
      id: map['id'] as int?,
      name: map['name'] as String,
      floor: map['floor'] as int?,
      capacity: map['capacity'] as int? ?? 1,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'floor': floor,
      'capacity': capacity,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
