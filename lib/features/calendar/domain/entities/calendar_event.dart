import 'package:mommies_groub/core/domain/semantic_types.dart';

/// Represents any scheduled item across the unified calendar (FR-17).
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.childId,
    required this.childName,
    required this.type,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    this.isCompleted = false,
    this.isReschedulePending = false,
    this.proposedNewTime,
    this.specialistName,
    this.locationOrMode,
  });

  final String id;
  final String childId;
  final String childName;
  final CalendarEntryType type;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final bool isCompleted;
  final bool isReschedulePending;
  final DateTime? proposedNewTime;
  final String? specialistName;
  final String? locationOrMode;

  CalendarEvent copyWith({
    String? id,
    String? childId,
    String? childName,
    CalendarEntryType? type,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    bool? isCompleted,
    bool? isReschedulePending,
    DateTime? proposedNewTime,
    String? specialistName,
    String? locationOrMode,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isCompleted: isCompleted ?? this.isCompleted,
      isReschedulePending: isReschedulePending ?? this.isReschedulePending,
      proposedNewTime: proposedNewTime ?? this.proposedNewTime,
      specialistName: specialistName ?? this.specialistName,
      locationOrMode: locationOrMode ?? this.locationOrMode,
    );
  }
}

/// Parameter object for creating a mother-added reminder.
class NewCalendarReminder {
  const NewCalendarReminder({
    required this.childId,
    required this.childName,
    required this.title,
    required this.startTime,
    this.description = '',
    this.endTime,
    this.locationOrMode,
  });

  final String childId;
  final String childName;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime? endTime;
  final String? locationOrMode;
}
