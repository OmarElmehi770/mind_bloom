import '../entities/calendar_event.dart';

abstract interface class CalendarRepository {
  Future<List<CalendarEvent>> getEvents({String? childId, DateTime? date});
  Future<CalendarEvent> addReminder(NewCalendarReminder reminder);
  Future<void> deleteReminder(String eventId);
  Future<CalendarEvent> snoozeAiTask({
    required String eventId,
    required Duration duration,
  });
  Future<CalendarEvent> completeEvent({
    required String eventId,
    required String childId,
  });
  Future<CalendarEvent> approveReschedule(String eventId);
  Future<CalendarEvent> declineReschedule(String eventId);
  Future<CalendarEvent> scheduleEvent(CalendarEvent event);
}
