import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/repositories/calendar_repository.dart';
import 'calendar_bloc_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarBlocEvent, CalendarState> {
  CalendarBloc(
    this._repo, {
    DateTime? initialDay,
  }) : super(_initialState(initialDay)) {
    on<CalendarEventsLoaded>(_onLoaded);
    on<CalendarDaySelected>(_onDaySelected);
    on<CalendarPageChanged>(_onPageChanged);
    on<CalendarFormatChanged>(_onFormatChanged);
    on<CalendarChildFilterChanged>(_onChildFilterChanged);
    on<CalendarReminderAdded>(_onReminderAdded);
    on<CalendarReminderDeleted>(_onReminderDeleted);
    on<CalendarAiTaskSnoozed>(_onAiTaskSnoozed);
    on<CalendarEventCompletionToggled>(_onCompletionToggled);
    on<CalendarRescheduleApproved>(_onRescheduleApproved);
    on<CalendarRescheduleDeclined>(_onRescheduleDeclined);
  }

  final CalendarRepository _repo;

  static CalendarState _initialState(DateTime? initialDay) {
    final day = initialDay ?? DateTime.now();
    return CalendarState(selectedDay: day, focusedDay: day);
  }

  Future<void> _onLoaded(
    CalendarEventsLoaded event,
    Emitter<CalendarState> emit,
  ) async {
    emit(state.copyWith(status: CalendarStatus.loading));
    try {
      final events = await _repo.getEvents();
      emit(state.copyWith(status: CalendarStatus.success, events: events));
    } catch (e) {
      emit(state.copyWith(
        status: CalendarStatus.failure,
        errorMessage: cleanErrorMessage(e),
      ));
    }
  }

  void _onDaySelected(
    CalendarDaySelected event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(
      selectedDay: event.selectedDay,
      focusedDay: event.focusedDay,
    ));
  }

  void _onPageChanged(
    CalendarPageChanged event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(focusedDay: event.focusedDay));
  }

  void _onFormatChanged(
    CalendarFormatChanged event,
    Emitter<CalendarState> emit,
  ) {
    emit(state.copyWith(calendarFormat: event.format));
  }

  void _onChildFilterChanged(
    CalendarChildFilterChanged event,
    Emitter<CalendarState> emit,
  ) {
    if (event.childId == null) {
      emit(state.copyWith(clearChildFilter: true));
    } else {
      emit(state.copyWith(selectedChildId: event.childId));
    }
  }

  Future<void> _onReminderAdded(
    CalendarReminderAdded event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      final created = await _repo.addReminder(event.reminder);
      emit(state.copyWith(
        events: [...state.events, created],
        selectedDay: created.startTime,
        focusedDay: created.startTime,
        feedbackMessage: 'Reminder saved to calendar!',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onReminderDeleted(
    CalendarReminderDeleted event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      await _repo.deleteReminder(event.eventId);
      final updatedEvents =
          state.events.where((e) => e.id != event.eventId).toList();
      emit(state.copyWith(
        events: updatedEvents,
        feedbackMessage: 'Reminder deleted.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onAiTaskSnoozed(
    CalendarAiTaskSnoozed event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      final snoozed = await _repo.snoozeAiTask(
        eventId: event.eventId,
        duration: event.duration,
      );
      final updated =
          state.events.map((e) => e.id == event.eventId ? snoozed : e).toList();
      emit(state.copyWith(events: updated));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onCompletionToggled(
    CalendarEventCompletionToggled event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      final updated = await _repo.completeEvent(
        eventId: event.eventId,
        childId: event.childId,
      );
      final events =
          state.events.map((e) => e.id == event.eventId ? updated : e).toList();
      emit(state.copyWith(
        events: events,
        feedbackMessage: updated.isCompleted
            ? 'Event marked completed!'
            : 'Event marked incomplete.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onRescheduleApproved(
    CalendarRescheduleApproved event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      final updated = await _repo.approveReschedule(event.eventId);
      final events =
          state.events.map((e) => e.id == event.eventId ? updated : e).toList();
      emit(state.copyWith(
        events: events,
        feedbackMessage: 'Reschedule approved! Calendar updated.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> _onRescheduleDeclined(
    CalendarRescheduleDeclined event,
    Emitter<CalendarState> emit,
  ) async {
    try {
      final updated = await _repo.declineReschedule(event.eventId);
      final events =
          state.events.map((e) => e.id == event.eventId ? updated : e).toList();
      emit(state.copyWith(
        events: events,
        feedbackMessage: 'Reschedule declined. Kept original time.',
      ));
    } catch (e) {
      emit(state.copyWith(errorMessage: cleanErrorMessage(e)));
    }
  }
}
