import 'package:equatable/equatable.dart';

enum TimelineEventType {
  game('Games'),
  milestone('Milestones'),
  assessment('Assessments'),
  activity('Activities');

  const TimelineEventType(this.label);
  final String label;

  String get displayName => label;
}

class TimelineEvent extends Equatable {
  const TimelineEvent({
    required this.id,
    required this.childId,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    this.score,
  });

  final String id;
  final String childId;
  final TimelineEventType type;
  final String title;
  final String description;
  final int? score;
  final DateTime timestamp;

  @override
  List<Object?> get props => [id, childId, type, title, description, score, timestamp];
}
