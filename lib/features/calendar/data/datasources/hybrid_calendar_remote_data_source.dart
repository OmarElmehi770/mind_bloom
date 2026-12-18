import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import '../../../activities/data/datasources/activities_remote_data_source.dart';
import '../../../activities/data/models/activity_models.dart';
import '../../../specialists/data/datasources/specialists_remote_data_source.dart';
import '../../../specialists/data/models/booking_model.dart';
import '../../../specialists/domain/entities/booking.dart';
import '../../domain/entities/calendar_event.dart';
import '../models/calendar_event_model.dart';
import 'calendar_remote_data_source.dart';

/// Hybrid Mode implementation of [CalendarRemoteDataSource]:
/// - Merges real Backend Appointments (Blue) + real Backend Assigned Activities (Orange)
///   with local/mock Personal Reminders (Green), local AI Tasks (Orange), and Game sessions (Purple).
class HybridCalendarRemoteDataSource implements CalendarRemoteDataSource {
  const HybridCalendarRemoteDataSource({
    required this.mock,
    required this.specialists,
    required this.activities,
  });

  final CalendarRemoteDataSourceImpl mock;
  final SpecialistsRemoteDataSource specialists;
  final ActivitiesRemoteDataSource activities;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<List<BookingModel>> _safeBookings(String? childId) async {
    try {
      return await specialists.getBookings(childId: childId);
    } catch (_) {
      return const <BookingModel>[];
    }
  }

  Future<List<ActivityTaskModel>> _safeTasks(String? childId) async {
    try {
      return childId != null && childId.isNotEmpty
          ? await activities.fetchTasks(childId)
          : await activities.fetchAllTasks();
    } catch (_) {
      return const <ActivityTaskModel>[];
    }
  }

  @override
  Future<List<CalendarEventModel>> getEvents({String? childId, DateTime? date}) async {
    final localEventsFuture = mock.getEvents(childId: childId, date: date);
    final bookingsFuture = _safeBookings(childId);
    final tasksFuture = _safeTasks(childId);

    final results = await Future.wait<dynamic>([
      localEventsFuture,
      bookingsFuture,
      tasksFuture,
    ]);

    final localEvents = (results[0] as List<CalendarEventModel>)
        .where((e) => e.type != CalendarEntryType.appointment)
        .toList();

    final bookingModels = results[1] as List<dynamic>;
    final taskModels = results[2] as List<ActivityTaskModel>;

    final merged = <CalendarEventModel>[...localEvents];

    for (final rawBooking in bookingModels) {
      final b = (rawBooking as dynamic).toEntity() as Booking;
      if (b.isCancelled || b.isRejected) continue;
      final localStart = b.dateTime.toLocal();
      if (date != null && !_sameDay(localStart, date)) continue;

      merged.add(CalendarEventModel(
        id: 'bk_${b.id}',
        childId: b.childId,
        childName: b.childName,
        type: CalendarEntryType.appointment,
        title: 'Consultation: ${b.specialistName}',
        description: b.notes ?? '${b.specialistTitle} (${b.status.displayName})',
        startTime: localStart,
        endTime: localStart.add(Duration(minutes: b.durationMinutes)),
        isCompleted: b.isCompleted,
        isReschedulePending: b.isPendingReschedule,
        proposedNewTime: b.proposedNewTime?.toLocal(),
        specialistName: b.specialistName,
        locationOrMode: b.isTelehealth ? 'Video Telehealth' : 'In-Person Clinic',
      ));
    }

    for (final taskModel in taskModels) {
      final t = taskModel.toEntity();
      if (t.isRetracted) continue;
      final localDue = t.dueDate.toLocal();
      if (date != null && !_sameDay(localDue, date)) continue;

      merged.add(CalendarEventModel(
        id: 'act_${t.id}',
        childId: t.childId,
        childName: t.childName ?? 'Child',
        type: CalendarEntryType.aiTask,
        title: t.title,
        description: t.instructions,
        startTime: localDue,
        endTime: localDue.add(Duration(minutes: t.durationMinutes ?? 15)),
        isCompleted: t.isCompleted,
        isReschedulePending: false,
        proposedNewTime: null,
        specialistName: t.assignedBy,
        locationOrMode: t.frequency ?? 'Assigned Activity',
      ));
    }

    merged.sort((a, b) => a.startTime.compareTo(b.startTime));
    return merged;
  }

  @override
  Future<CalendarEventModel> addReminder(NewCalendarReminder reminder) =>
      mock.addReminder(reminder);

  @override
  Future<void> deleteReminder(String eventId) => mock.deleteReminder(eventId);

  @override
  Future<CalendarEventModel> snoozeAiTask({
    required String eventId,
    required Duration duration,
  }) async {
    if (eventId.startsWith('act_')) {
      throw const ValidationException(
        'Specialist-assigned activities cannot be snoozed from the calendar yet.',
      );
    }
    return mock.snoozeAiTask(eventId: eventId, duration: duration);
  }

  @override
  Future<CalendarEventModel> completeEvent({
    required String eventId,
    required String childId,
  }) async {
    if (eventId.startsWith('act_')) {
      final assignmentId = eventId.substring(4);
      final updatedTask = (await activities.markTaskComplete(assignmentId)).toEntity();
      final localDue = updatedTask.dueDate.toLocal();
      return CalendarEventModel(
        id: eventId,
        childId: updatedTask.childId,
        childName: updatedTask.childName ?? 'Child',
        type: CalendarEntryType.aiTask,
        title: updatedTask.title,
        description: updatedTask.instructions,
        startTime: localDue,
        endTime: localDue.add(Duration(minutes: updatedTask.durationMinutes ?? 15)),
        isCompleted: updatedTask.isCompleted,
        specialistName: updatedTask.assignedBy,
        locationOrMode: updatedTask.frequency ?? 'Assigned Activity',
      );
    }
    if (eventId.startsWith('bk_')) {
      throw const ValidationException(
        'Specialist appointments are marked completed by your specialist.',
      );
    }
    return mock.completeEvent(eventId: eventId, childId: childId);
  }

  @override
  Future<CalendarEventModel> approveReschedule(String eventId) async {
    if (eventId.startsWith('bk_')) {
      throw const ValidationException(
        'Responding to specialist reschedule proposals is not yet supported by the server.',
      );
    }
    return mock.approveReschedule(eventId);
  }

  @override
  Future<CalendarEventModel> declineReschedule(String eventId) async {
    if (eventId.startsWith('bk_')) {
      throw const ValidationException(
        'Responding to specialist reschedule proposals is not yet supported by the server.',
      );
    }
    return mock.declineReschedule(eventId);
  }

  @override
  Future<CalendarEventModel> scheduleEvent(CalendarEvent event) =>
      mock.scheduleEvent(event);
}
