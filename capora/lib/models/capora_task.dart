enum CaporaPriority { low, medium, high }

extension CaporaPriorityLabel on CaporaPriority {
  String get displayLabel => name.toUpperCase();
}

class CaporaTask {
  final String id;
  final String title;
  final String category;
  final CaporaPriority priority;
  final bool isCompleted;
  final DateTime createdAt;

  const CaporaTask({
    required this.id,
    required this.title,
    required this.category,
    this.priority = CaporaPriority.medium,
    this.isCompleted = false,
    required this.createdAt,
  });

  CaporaTask copyWith({
    String? id,
    String? title,
    String? category,
    CaporaPriority? priority,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return CaporaTask(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
