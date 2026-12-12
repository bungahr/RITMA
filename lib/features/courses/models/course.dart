class Course {
  final int? id;
  final String name;
  final String? lecturer;
  final DateTime createdAt;

  const Course({
    this.id,
    required this.name,
    this.lecturer,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'lecturer': lecturer,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int?,
      name: map['name'] as String,
      lecturer: map['lecturer'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
