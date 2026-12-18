import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/core/usecase/usecase.dart';
import '../entities/calendar_event.dart';
import '../repositories/calendar_repository.dart';

class GetCalendarEventsParams {
  const GetCalendarEventsParams({this.childId, this.date});
  final String? childId;
  final DateTime? date;
}

class GetCalendarEventsUseCase implements UseCase<List<CalendarEvent>, GetCalendarEventsParams> {
  const GetCalendarEventsUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<List<CalendarEvent>>> call(GetCalendarEventsParams params) {
    return _repository.getEvents(childId: params.childId, date: params.date);
  }
}

class AddReminderUseCase implements UseCase<CalendarEvent, NewCalendarReminder> {
  const AddReminderUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<CalendarEvent>> call(NewCalendarReminder params) {
    return _repository.addReminder(params);
  }
}

class DeleteReminderUseCase implements UseCase<void, String> {
  const DeleteReminderUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<void>> call(String eventId) {
    return _repository.deleteReminder(eventId);
  }
}

class SnoozeAiTaskParams {
  const SnoozeAiTaskParams({required this.eventId, required this.duration});
  final String eventId;
  final Duration duration;
}

class SnoozeAiTaskUseCase implements UseCase<CalendarEvent, SnoozeAiTaskParams> {
  const SnoozeAiTaskUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<CalendarEvent>> call(SnoozeAiTaskParams params) {
    return _repository.snoozeAiTask(eventId: params.eventId, duration: params.duration);
  }
}

class CompleteCalendarEventParams {
  const CompleteCalendarEventParams({required this.eventId, required this.childId});
  final String eventId;
  final String childId;
}

class CompleteCalendarEventUseCase implements UseCase<CalendarEvent, CompleteCalendarEventParams> {
  const CompleteCalendarEventUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<CalendarEvent>> call(CompleteCalendarEventParams params) {
    return _repository.completeEvent(eventId: params.eventId, childId: params.childId);
  }
}

class ApproveRescheduleUseCase implements UseCase<CalendarEvent, String> {
  const ApproveRescheduleUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<CalendarEvent>> call(String eventId) {
    return _repository.approveReschedule(eventId);
  }
}

class DeclineRescheduleUseCase implements UseCase<CalendarEvent, String> {
  const DeclineRescheduleUseCase(this._repository);
  final CalendarRepository _repository;

  @override
  Future<Result<CalendarEvent>> call(String eventId) {
    return _repository.declineReschedule(eventId);
  }
}
