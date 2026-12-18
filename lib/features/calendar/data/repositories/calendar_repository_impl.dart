import '../../domain/entities/calendar_event.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/calendar_remote_data_source.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  const CalendarRepositoryImpl(this._dataSource);

  final CalendarRemoteDataSource _dataSource;

  @override
  Future<List<CalendarEvent>> getEvents({String? childId, DateTime? date}) =>
      _dataSource.getEvents(childId: childId, date: date);

  @override
  Future<CalendarEvent> addReminder(NewCalendarReminder reminder) =>
      _dataSource.addReminder(reminder);

  @override
  Future<void> deleteReminder(String eventId) =>
      _dataSource.deleteReminder(eventId);

  @override
  Future<CalendarEvent> snoozeAiTask({
    required String eventId,
    required Duration duration,
  }) =>
      _dataSource.snoozeAiTask(eventId: eventId, duration: duration);

  @override
  Future<CalendarEvent> completeEvent({
    required String eventId,
    required String childId,
  }) =>
      _dataSource.completeEvent(eventId: eventId, childId: childId);

  @override
  Future<CalendarEvent> approveReschedule(String eventId) =>
      _dataSource.approveReschedule(eventId);

  @override
  Future<CalendarEvent> declineReschedule(String eventId) =>
      _dataSource.declineReschedule(eventId);

  @override
  Future<CalendarEvent> scheduleEvent(CalendarEvent event) =>
      _dataSource.scheduleEvent(event);
}
