class Task {
  final int? id;
  final int courseId;
  final String title;
  final String description;
  final DateTime deadline;
  final String status;
  final DateTime createdAt;

  const Task({
    this.id,
    required this.courseId,
    required this.title,
    this.description = '',
    required this.deadline,
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      deadline: DateTime.parse(map['deadline'] as String),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
