class Observation {
  const Observation({
    required this.id,
    required this.childId,
    required this.category,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String childId;
  final String category;
  final String note;
  final DateTime createdAt;

  DateTime get timestamp => createdAt;

  Observation copyWith({
    String? category,
    String? note,
  }) =>
      Observation(
        id: id,
        childId: childId,
        category: category ?? this.category,
        note: note ?? this.note,
        createdAt: createdAt,
      );
}
