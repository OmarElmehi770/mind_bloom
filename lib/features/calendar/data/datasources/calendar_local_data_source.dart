import 'package:uuid/uuid.dart';

import 'package:mommies_groub/core/storage/local_storage_service.dart';
import 'package:mommies_groub/core/utils/app_types.dart';

import '../../domain/entities/calendar_event.dart';
import '../models/calendar_event_model.dart';

abstract interface class CalendarLocalDataSource {
  Future<List<CalendarEventModel>> getEvents({String? childId, DateTime? date});
  Future<CalendarEventModel> addReminder(NewCalendarReminder reminder);
  Future<void> deleteReminder(String eventId);
  Future<CalendarEventModel> snoozeAiTask({
    required String eventId,
    required Duration duration,
  });
  Future<CalendarEventModel> completeEvent({
    required String eventId,
    required String childId,
  });
  Future<CalendarEventModel> approveReschedule(String eventId);
  Future<CalendarEventModel> declineReschedule(String eventId);
  Future<CalendarEventModel> scheduleEvent(CalendarEvent event);
}

class CalendarLocalDataSourceImpl implements CalendarLocalDataSource {
  CalendarLocalDataSourceImpl(this._storage, {this.uuid = const Uuid()});

  final LocalStorageService _storage;
  final Uuid uuid;

  @override
  Future<List<CalendarEventModel>> getEvents({
    String? childId,
    DateTime? date,
  }) async {
    final rows = _storage.getCalendarEvents();
    final filtered = rows.where((row) {
      if (childId != null && row['childId'] != childId) {
        return false;
      }
      if (date != null) {
        final start = DateTime.parse(row['startTime'] as String);
        final sameDay =
            start.year == date.year &&
            start.month == date.month &&
            start.day == date.day;
        if (!sameDay) return false;
      }
      return true;
    });

    final events = filtered.map(CalendarEventModel.fromJson).toList();
    events.sort((a, b) => a.startTime.compareTo(b.startTime));
    return events;
  }

  @override
  Future<CalendarEventModel> addReminder(NewCalendarReminder reminder) async {
    if (reminder.title.trim().isEmpty) {
      throw Exception('Reminder title cannot be empty.');
    }

    final newEvent = CalendarEventModel(
      id: 'rem_${uuid.v4().substring(0, 8)}',
      childId: reminder.childId,
      childName: reminder.childName,
      type: CalendarEntryType.reminder,
      title: reminder.title.trim(),
      description: reminder.description.trim(),
      startTime: reminder.startTime,
      endTime:
          reminder.endTime ??
          reminder.startTime.add(const Duration(minutes: 15)),
      isCompleted: false,
      isReschedulePending: false,
      proposedNewTime: null,
      specialistName: null,
      locationOrMode: reminder.locationOrMode,
    );

    final rows = _storage.getCalendarEvents();
    rows.add(newEvent.toJson());
    await _storage.saveCalendarEvents(rows);
    return newEvent;
  }

  @override
  Future<void> deleteReminder(String eventId) async {
    final rows = _storage.getCalendarEvents();
    final index = rows.indexWhere((r) => r['id'] == eventId);
    if (index < 0) {
      throw Exception('Calendar event not found.');
    }

    if (rows[index]['type'] != CalendarEntryType.reminder.name) {
      throw Exception(
        'Only personal reminders can be deleted from the calendar.',
      );
    }

    rows.removeAt(index);
    await _storage.saveCalendarEvents(rows);
  }

  @override
  Future<CalendarEventModel> snoozeAiTask({
    required String eventId,
    required Duration duration,
  }) async {
    final rows = _storage.getCalendarEvents();
    final index = rows.indexWhere((r) => r['id'] == eventId);
    if (index < 0) {
      throw Exception('Task not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(rows[index]);
    if (currentEvent.type != CalendarEntryType.aiTask) {
      throw Exception('Only AI-assigned tasks can be snoozed.');
    }

    final snoozed = CalendarEventModel.fromEntity(
      currentEvent.copyWith(
        startTime: currentEvent.startTime.add(duration),
        endTime: currentEvent.endTime.add(duration),
      ),
    );
    rows[index] = snoozed.toJson();
    await _storage.saveCalendarEvents(rows);
    return snoozed;
  }

  @override
  Future<CalendarEventModel> completeEvent({
    required String eventId,
    required String childId,
  }) async {
    final rows = _storage.getCalendarEvents();
    final index = rows.indexWhere((r) => r['id'] == eventId);
    if (index < 0) {
      throw Exception('Event not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(rows[index]);
    final updated = CalendarEventModel.fromEntity(
      currentEvent.copyWith(isCompleted: !currentEvent.isCompleted),
    );
    rows[index] = updated.toJson();
    await _storage.saveCalendarEvents(rows);
    return updated;
  }

  @override
  Future<CalendarEventModel> approveReschedule(String eventId) async {
    final rows = _storage.getCalendarEvents();
    final index = rows.indexWhere((r) => r['id'] == eventId);
    if (index < 0) {
      throw Exception('Event not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(rows[index]);
    if (!currentEvent.isReschedulePending ||
        currentEvent.proposedNewTime == null) {
      throw Exception('No pending reschedule request for this event.');
    }

    final duration = currentEvent.endTime.difference(currentEvent.startTime);
    final newStart = currentEvent.proposedNewTime!;
    final approved = CalendarEventModel.fromEntity(
      currentEvent.copyWith(
        startTime: newStart,
        endTime: newStart.add(duration),
        isReschedulePending: false,
        proposedNewTime: null,
      ),
    );
    rows[index] = approved.toJson();
    await _storage.saveCalendarEvents(rows);
    return approved;
  }

  @override
  Future<CalendarEventModel> declineReschedule(String eventId) async {
    final rows = _storage.getCalendarEvents();
    final index = rows.indexWhere((r) => r['id'] == eventId);
    if (index < 0) {
      throw Exception('Event not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(rows[index]);
    final declined = CalendarEventModel.fromEntity(
      currentEvent.copyWith(isReschedulePending: false, proposedNewTime: null),
    );
    rows[index] = declined.toJson();
    await _storage.saveCalendarEvents(rows);
    return declined;
  }

  @override
  Future<CalendarEventModel> scheduleEvent(CalendarEvent event) async {
    final model = CalendarEventModel.fromEntity(event);
    final rows = _storage.getCalendarEvents();
    rows.add(model.toJson());
    await _storage.saveCalendarEvents(rows);
    return model;
  }
}
