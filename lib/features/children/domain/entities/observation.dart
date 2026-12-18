import 'package:equatable/equatable.dart';

class Observation extends Equatable {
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

  @override
  List<Object?> get props => [id, childId, category, note, createdAt];
}
