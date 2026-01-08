class DailyEntry {
  final String id;
  final DateTime date;
  final String? mindTrash; // Not saved - just for display, deleted when thrown away
  final List<String> brags;
  final List<String> gratitudes;
  final List<String> celebrations;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyEntry({
    required this.id,
    required this.date,
    this.mindTrash,
    this.brags = const [],
    this.gratitudes = const [],
    this.celebrations = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  DailyEntry copyWith({
    String? id,
    DateTime? date,
    String? mindTrash,
    List<String>? brags,
    List<String>? gratitudes,
    List<String>? celebrations,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      mindTrash: mindTrash ?? this.mindTrash,
      brags: brags ?? this.brags,
      gratitudes: gratitudes ?? this.gratitudes,
      celebrations: celebrations ?? this.celebrations,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'brags': brags.join('|||'), // Use delimiter to store list as string
      'gratitudes': gratitudes.join('|||'),
      'celebrations': celebrations.join('|||'),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DailyEntry.fromMap(Map<String, dynamic> map) {
    return DailyEntry(
      id: map['id'],
      date: DateTime.parse(map['date']),
      mindTrash: null, // Never load mind trash from database
      brags: map['brags'].isEmpty ? [] : (map['brags'] as String).split('|||'),
      gratitudes: map['gratitudes'].isEmpty ? [] : (map['gratitudes'] as String).split('|||'),
      celebrations: map['celebrations'].isEmpty ? [] : (map['celebrations'] as String).split('|||'),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }
}
