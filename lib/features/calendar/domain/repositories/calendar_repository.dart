import 'package:mommies_groub/core/result/result.dart';
import '../entities/calendar_event.dart';

abstract interface class CalendarRepository {
  Future<Result<List<CalendarEvent>>> getEvents({String? childId, DateTime? date});
  Future<Result<CalendarEvent>> addReminder(NewCalendarReminder reminder);
  Future<Result<void>> deleteReminder(String eventId);
  Future<Result<CalendarEvent>> snoozeAiTask({required String eventId, required Duration duration});
  Future<Result<CalendarEvent>> completeEvent({required String eventId, required String childId});
  Future<Result<CalendarEvent>> approveReschedule(String eventId);
  Future<Result<CalendarEvent>> declineReschedule(String eventId);
  Future<Result<CalendarEvent>> scheduleEvent(CalendarEvent event);
}
