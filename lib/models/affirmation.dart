class Affirmation {
  final String id;
  final String text;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDefault; // Track if it's a pre-installed affirmation

  Affirmation({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.isDefault = false,
  });

  Affirmation copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDefault,
  }) {
    return Affirmation(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory Affirmation.fromMap(Map<String, dynamic> map) {
    return Affirmation(
      id: map['id'],
      text: map['text'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isDefault: map['isDefault'] == 1,
    );
  }
}
