import '../../domain/entities/timeline_event.dart';

class TimelineEventModel {
  const TimelineEventModel({
    required this.id,
    required this.childId,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    this.score,
  });

  factory TimelineEventModel.fromJson(Map<String, dynamic> json) => TimelineEventModel(
        id: json['id'] as String,
        childId: json['childId'] as String,
        type: TimelineEventType.values.byName(json['type'] as String),
        title: json['title'] as String,
        description: json['description'] as String,
        score: (json['score'] as num?)?.toInt(),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );

  factory TimelineEventModel.fromEntity(TimelineEvent event) => TimelineEventModel(
        id: event.id,
        childId: event.childId,
        type: event.type,
        title: event.title,
        description: event.description,
        score: event.score,
        timestamp: event.timestamp,
      );

  final String id;
  final String childId;
  final TimelineEventType type;
  final String title;
  final String description;
  final int? score;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'type': type.name,
        'title': title,
        'description': description,
        'score': score,
        'timestamp': timestamp.toIso8601String(),
      };

  TimelineEvent toEntity() => TimelineEvent(
        id: id,
        childId: childId,
        type: type,
        title: title,
        description: description,
        score: score,
        timestamp: timestamp,
      );
}
