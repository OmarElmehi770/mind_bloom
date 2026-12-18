import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/calendar_event.dart';
import '../../domain/usecases/calendar_usecases.dart';
import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit({
    required this.getCalendarEvents,
    required this.addReminder,
    required this.deleteReminder,
    required this.snoozeAiTaskUseCase,
    required this.completeEvent,
    required this.approveRescheduleUseCase,
    required this.declineRescheduleUseCase,
    DateTime? initialDay,
  }) : super(_initialState(initialDay));

  static CalendarState _initialState(DateTime? initialDay) {
    final day = initialDay ?? DateTime.now();
    return CalendarState(selectedDay: day, focusedDay: day);
  }

  final GetCalendarEventsUseCase getCalendarEvents;
  final AddReminderUseCase addReminder;
  final DeleteReminderUseCase deleteReminder;
  final SnoozeAiTaskUseCase snoozeAiTaskUseCase;
  final CompleteCalendarEventUseCase completeEvent;
  final ApproveRescheduleUseCase approveRescheduleUseCase;
  final DeclineRescheduleUseCase declineRescheduleUseCase;

  Future<void> loadEvents() async {
    emit(state.copyWith(status: CalendarStatus.loading));
    final result = await getCalendarEvents(const GetCalendarEventsParams());
    result.fold(
      (failure) => emit(state.copyWith(
        status: CalendarStatus.failure,
        errorMessage: failure.message,
      )),
      (events) => emit(state.copyWith(
        status: CalendarStatus.success,
        events: events,
      )),
    );
  }

  void onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    emit(state.copyWith(
      selectedDay: selectedDay,
      focusedDay: focusedDay,
    ));
  }

  void onPageChanged(DateTime focusedDay) {
    emit(state.copyWith(focusedDay: focusedDay));
  }

  void onFormatChanged(CalendarFormat format) {
    emit(state.copyWith(calendarFormat: format));
  }

  void onChildFilterChanged(String? childId) {
    if (childId == null) {
      emit(state.copyWith(clearChildFilter: true));
    } else {
      emit(state.copyWith(selectedChildId: childId));
    }
  }

  Future<bool> createReminder(NewCalendarReminder reminder) async {
    final result = await addReminder(reminder);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (created) {
        final updatedEvents = [...state.events, created];
        emit(state.copyWith(
          events: updatedEvents,
          selectedDay: created.startTime,
          focusedDay: created.startTime,
        ));
        return true;
      },
    );
  }

  Future<bool> deletePersonalReminder(String eventId) async {
    final result = await deleteReminder(eventId);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (_) {
        final updatedEvents = state.events.where((e) => e.id != eventId).toList();
        emit(state.copyWith(events: updatedEvents));
        return true;
      },
    );
  }

  Future<bool> snoozeAiTask(String eventId, Duration duration) async {
    final result = await snoozeAiTaskUseCase(SnoozeAiTaskParams(
      eventId: eventId,
      duration: duration,
    ));
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (snoozed) {
        final updated = state.events.map((e) => e.id == eventId ? snoozed : e).toList();
        emit(state.copyWith(events: updated));
        return true;
      },
    );
  }

  Future<bool> toggleComplete(String eventId, String childId) async {
    final result = await completeEvent(CompleteCalendarEventParams(
      eventId: eventId,
      childId: childId,
    ));
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (updated) {
        final events = state.events.map((e) => e.id == eventId ? updated : e).toList();
        emit(state.copyWith(events: events));
        return true;
      },
    );
  }

  Future<bool> approveReschedule(String eventId) async {
    final result = await approveRescheduleUseCase(eventId);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (updated) {
        final events = state.events.map((e) => e.id == eventId ? updated : e).toList();
        emit(state.copyWith(events: events));
        return true;
      },
    );
  }

  Future<bool> declineReschedule(String eventId) async {
    final result = await declineRescheduleUseCase(eventId);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (updated) {
        final events = state.events.map((e) => e.id == eventId ? updated : e).toList();
        emit(state.copyWith(events: events));
        return true;
      },
    );
  }
}
