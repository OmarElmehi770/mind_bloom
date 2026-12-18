import 'package:mommies_groub/core/result/result.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/calendar_remote_data_source.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  const CalendarRepositoryImpl(this._dataSource);

  final CalendarRemoteDataSource _dataSource;

  @override
  Future<Result<List<CalendarEvent>>> getEvents({String? childId, DateTime? date}) {
    return guard(() => _dataSource.getEvents(childId: childId, date: date));
  }

  @override
  Future<Result<CalendarEvent>> addReminder(NewCalendarReminder reminder) {
    return guard(() => _dataSource.addReminder(reminder));
  }

  @override
  Future<Result<void>> deleteReminder(String eventId) {
    return guard(() => _dataSource.deleteReminder(eventId));
  }

  @override
  Future<Result<CalendarEvent>> snoozeAiTask({
    required String eventId,
    required Duration duration,
  }) {
    return guard(() => _dataSource.snoozeAiTask(eventId: eventId, duration: duration));
  }

  @override
  Future<Result<CalendarEvent>> completeEvent({
    required String eventId,
    required String childId,
  }) {
    return guard(() => _dataSource.completeEvent(eventId: eventId, childId: childId));
  }

  @override
  Future<Result<CalendarEvent>> approveReschedule(String eventId) {
    return guard(() => _dataSource.approveReschedule(eventId));
  }

  @override
  Future<Result<CalendarEvent>> declineReschedule(String eventId) {
    return guard(() => _dataSource.declineReschedule(eventId));
  }

  @override
  Future<Result<CalendarEvent>> scheduleEvent(CalendarEvent event) {
    return guard(() => _dataSource.scheduleEvent(event));
  }
}
