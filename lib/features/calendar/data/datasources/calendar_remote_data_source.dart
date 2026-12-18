import 'package:uuid/uuid.dart';

import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/mock/mock_database.dart';
import 'package:mommies_groub/core/mock/mock_latency.dart';
import '../../domain/entities/calendar_event.dart';
import '../models/calendar_event_model.dart';

abstract interface class CalendarRemoteDataSource {
  Future<List<CalendarEventModel>> getEvents({String? childId, DateTime? date});
  Future<CalendarEventModel> addReminder(NewCalendarReminder reminder);
  Future<void> deleteReminder(String eventId);
  Future<CalendarEventModel> snoozeAiTask({required String eventId, required Duration duration});
  Future<CalendarEventModel> completeEvent({required String eventId, required String childId});
  Future<CalendarEventModel> approveReschedule(String eventId);
  Future<CalendarEventModel> declineReschedule(String eventId);
  Future<CalendarEventModel> scheduleEvent(CalendarEvent event);
}

class CalendarRemoteDataSourceImpl implements CalendarRemoteDataSource {
  CalendarRemoteDataSourceImpl(this._db, [MockLatency? latency, this.uuid = const Uuid()])
      : _latency = latency ?? MockLatency.none();

  final MockDatabase _db;
  final MockLatency _latency;
  final Uuid uuid;

  static const _table = 'calendar_events';
  static const _timelineTable = 'timeline_events';

  @override
  Future<List<CalendarEventModel>> getEvents({String? childId, DateTime? date}) async {
    await _latency();
    final rows = _db.where(_table, (row) {
      if (childId != null && row['childId'] != childId) {
        return false;
      }
      if (date != null) {
        final start = DateTime.parse(row['startTime'] as String);
        final sameDay = start.year == date.year &&
            start.month == date.month &&
            start.day == date.day;
        if (!sameDay) return false;
      }
      return true;
    });

    final events = rows.map(CalendarEventModel.fromJson).toList();
    // Sort chronologically by startTime
    events.sort((a, b) => a.startTime.compareTo(b.startTime));
    return events;
  }

  @override
  Future<CalendarEventModel> addReminder(NewCalendarReminder reminder) async {
    await _latency();
    if (reminder.title.trim().isEmpty) {
      throw const ServerException('Reminder title cannot be empty.');
    }

    final newEvent = CalendarEventModel(
      id: 'rem_${uuid.v4().substring(0, 8)}',
      childId: reminder.childId,
      childName: reminder.childName,
      type: CalendarEntryType.reminder,
      title: reminder.title.trim(),
      description: reminder.description.trim(),
      startTime: reminder.startTime,
      endTime: reminder.endTime ?? reminder.startTime.add(const Duration(minutes: 15)),
      isCompleted: false,
      isReschedulePending: false,
      proposedNewTime: null,
      specialistName: null,
      locationOrMode: reminder.locationOrMode,
    );

    await _db.insert(_table, newEvent.toJson());
    return newEvent;
  }

  @override
  Future<void> deleteReminder(String eventId) async {
    await _latency();
    final row = _db.findById(_table, eventId);
    if (row == null) {
      throw const NotFoundException('Calendar event not found.');
    }

    if (row['type'] != CalendarEntryType.reminder.name) {
      throw const ServerException('Only personal reminders can be deleted from the calendar.');
    }

    final deleted = await _db.delete(_table, eventId);
    if (!deleted) {
      throw const NotFoundException('Could not delete calendar event.');
    }
  }

  @override
  Future<CalendarEventModel> snoozeAiTask({
    required String eventId,
    required Duration duration,
  }) async {
    await _latency();
    final row = _db.findById(_table, eventId);
    if (row == null) {
      throw const NotFoundException('Task not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(row);
    if (currentEvent.type != CalendarEntryType.aiTask) {
      throw const ServerException('Only AI-assigned tasks can be snoozed.');
    }

    final snoozedEvent = currentEvent.copyWith(
      startTime: currentEvent.startTime.add(duration),
      endTime: currentEvent.endTime.add(duration),
    );

    final updated = await _db.update(_table, CalendarEventModel.fromEntity(snoozedEvent).toJson());
    if (updated == null) {
      throw const ServerException('Failed to snooze task.');
    }
    return CalendarEventModel.fromJson(updated);
  }

  @override
  Future<CalendarEventModel> completeEvent({
    required String eventId,
    required String childId,
  }) async {
    await _latency();
    final row = _db.findById(_table, eventId);
    if (row == null) {
      throw const NotFoundException('Event not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(row);
    final nextStatus = !currentEvent.isCompleted;

    final updatedEvent = currentEvent.copyWith(isCompleted: nextStatus);
    final updated = await _db.update(_table, CalendarEventModel.fromEntity(updatedEvent).toJson());
    if (updated == null) {
      throw const ServerException('Failed to update event status.');
    }

    // When newly completed, record in progress timeline for child
    if (nextStatus) {
      final timelineId = 'te_${uuid.v4().substring(0, 8)}';
      await _db.insert(_timelineTable, {
        'id': timelineId,
        'childId': childId,
        'type': currentEvent.type.name,
        'title': 'Completed: ${currentEvent.title}',
        'description': 'Completed scheduled ${currentEvent.type.label.toLowerCase()} on MindBloom.',
        'score': null,
        'timestamp': DateTime.now().toIso8601String(),
      });
    }

    return CalendarEventModel.fromJson(updated);
  }

  @override
  Future<CalendarEventModel> approveReschedule(String eventId) async {
    await _latency();
    final row = _db.findById(_table, eventId);
    if (row == null) {
      throw const NotFoundException('Event not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(row);
    if (!currentEvent.isReschedulePending || currentEvent.proposedNewTime == null) {
      throw const ServerException('No pending reschedule request for this event.');
    }

    final duration = currentEvent.endTime.difference(currentEvent.startTime);
    final newStart = currentEvent.proposedNewTime!;
    final newEnd = newStart.add(duration);

    final approvedEvent = currentEvent.copyWith(
      startTime: newStart,
      endTime: newEnd,
      isReschedulePending: false,
      proposedNewTime: null,
    );

    final updated = await _db.update(_table, CalendarEventModel.fromEntity(approvedEvent).toJson());
    if (updated == null) {
      throw const ServerException('Failed to approve reschedule.');
    }
    return CalendarEventModel.fromJson(updated);
  }

  @override
  Future<CalendarEventModel> declineReschedule(String eventId) async {
    await _latency();
    final row = _db.findById(_table, eventId);
    if (row == null) {
      throw const NotFoundException('Event not found.');
    }

    final currentEvent = CalendarEventModel.fromJson(row);
    final declinedEvent = currentEvent.copyWith(
      isReschedulePending: false,
      proposedNewTime: null,
    );

    final updated = await _db.update(_table, CalendarEventModel.fromEntity(declinedEvent).toJson());
    if (updated == null) {
      throw const ServerException('Failed to decline reschedule.');
    }
    return CalendarEventModel.fromJson(updated);
  }

  @override
  Future<CalendarEventModel> scheduleEvent(CalendarEvent event) async {
    await _latency();
    final model = CalendarEventModel.fromEntity(event);
    await _db.insert(_table, model.toJson());
    return model;
  }
}
