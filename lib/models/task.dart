class Task {
  final String id;
  final String title;
  final bool isCompleted;
  final TaskType type;
  final TaskSection section;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? frequency; // For recurring tasks: 'daily', 'weekly', 'biweekly', 'monthly', 'every_3_months', 'every_6_months', 'yearly'
  final DateTime? nextDueDate; // For recurring tasks
  final bool syncToCalendar;

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.type,
    required this.section,
    required this.createdAt,
    this.completedAt,
    this.frequency,
    this.nextDueDate,
    this.syncToCalendar = false,
  });

  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    TaskType? type,
    TaskSection? section,
    DateTime? createdAt,
    DateTime? completedAt,
    String? frequency,
    DateTime? nextDueDate,
    bool? syncToCalendar,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      type: type ?? this.type,
      section: section ?? this.section,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      frequency: frequency ?? this.frequency,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      syncToCalendar: syncToCalendar ?? this.syncToCalendar,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
      'type': type.toString(),
      'section': section.toString(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'frequency': frequency,
      'nextDueDate': nextDueDate?.toIso8601String(),
      'syncToCalendar': syncToCalendar ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      isCompleted: map['isCompleted'] == 1,
      type: TaskType.values.firstWhere((e) => e.toString() == map['type']),
      section: TaskSection.values.firstWhere((e) => e.toString() == map['section']),
      createdAt: DateTime.parse(map['createdAt']),
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
      frequency: map['frequency'],
      nextDueDate: map['nextDueDate'] != null ? DateTime.parse(map['nextDueDate']) : null,
      syncToCalendar: map['syncToCalendar'] == 1,
    );
  }
}

enum TaskType {
  oneTime,
  recurring,
}

enum TaskSection {
  now,
  later,
  recurring,
}
