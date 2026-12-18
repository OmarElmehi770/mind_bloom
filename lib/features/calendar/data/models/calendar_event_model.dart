import 'package:mommies_groub/core/domain/semantic_types.dart';
import '../../domain/entities/calendar_event.dart';

class CalendarEventModel extends CalendarEvent {
  const CalendarEventModel({
    required super.id,
    required super.childId,
    required super.childName,
    required super.type,
    required super.title,
    required super.description,
    required super.startTime,
    required super.endTime,
    super.isCompleted,
    super.isReschedulePending,
    super.proposedNewTime,
    super.specialistName,
    super.locationOrMode,
  });

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    final typeStr = json['type'] as String? ?? 'reminder';
    final type = CalendarEntryType.values.firstWhere(
      (t) => t.name.toLowerCase() == typeStr.toLowerCase(),
      orElse: () => CalendarEntryType.reminder,
    );

    return CalendarEventModel(
      id: json['id'] as String,
      childId: json['childId'] as String,
      childName: json['childName'] as String? ?? 'Child',
      type: type,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
      isReschedulePending: json['isReschedulePending'] as bool? ?? false,
      proposedNewTime: json['proposedNewTime'] != null
          ? DateTime.parse(json['proposedNewTime'] as String)
          : null,
      specialistName: json['specialistName'] as String?,
      locationOrMode: json['locationOrMode'] as String?,
    );
  }

  factory CalendarEventModel.fromEntity(CalendarEvent entity) {
    return CalendarEventModel(
      id: entity.id,
      childId: entity.childId,
      childName: entity.childName,
      type: entity.type,
      title: entity.title,
      description: entity.description,
      startTime: entity.startTime,
      endTime: entity.endTime,
      isCompleted: entity.isCompleted,
      isReschedulePending: entity.isReschedulePending,
      proposedNewTime: entity.proposedNewTime,
      specialistName: entity.specialistName,
      locationOrMode: entity.locationOrMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'childId': childId,
      'childName': childName,
      'type': type.name,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'isCompleted': isCompleted,
      'isReschedulePending': isReschedulePending,
      'proposedNewTime': proposedNewTime?.toIso8601String(),
      'specialistName': specialistName,
      'locationOrMode': locationOrMode,
    };
  }
}
