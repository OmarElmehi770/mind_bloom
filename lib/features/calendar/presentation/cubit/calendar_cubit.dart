import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/utils/app_types.dart';
import '../../domain/entities/calendar_event.dart';
import '../../domain/repositories/calendar_repository.dart';
import 'calendar_state.dart';

class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit(this._repo, {DateTime? initialDay})
    : _selectedDay = initialDay ?? DateTime.now(),
      _focusedDay = initialDay ?? DateTime.now(),
      super(CalendarInitial());

  final CalendarRepository _repo;

  DateTime _selectedDay;
  DateTime _focusedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  String? _selectedChildId;

  DateTime get selectedDay => _selectedDay;

  CalendarSuccess _buildSuccess(
    List<CalendarEvent> events, {
    bool isSubmitting = false,
    String? feedbackMessage,
    String? errorMessage,
  }) {
    return CalendarSuccess(
      events: events,
      selectedDay: _selectedDay,
      focusedDay: _focusedDay,
      calendarFormat: _calendarFormat,
      selectedChildId: _selectedChildId,
      isSubmitting: isSubmitting,
      feedbackMessage: feedbackMessage,
      errorMessage: errorMessage,
    );
  }

  Future<void> loadEvents() async {
    if (state is CalendarLoading ||
        (state is CalendarSuccess && (state as CalendarSuccess).isSubmitting)) {
      return;
    }

    final previous = state is CalendarSuccess ? state as CalendarSuccess : null;
    if (previous == null) {
      emit(CalendarLoading());
    } else {
      emit(_buildSuccess(previous.events, isSubmitting: true));
    }

    try {
      final events = await _repo.getEvents();
      emit(_buildSuccess(events));
    } catch (e) {
      if (previous != null) {
        emit(
          _buildSuccess(previous.events, errorMessage: cleanErrorMessage(e)),
        );
      } else {
        emit(CalendarError(message: cleanErrorMessage(e)));
      }
    }
  }

  void selectDay(DateTime selectedDay, DateTime focusedDay) {
    _selectedDay = selectedDay;
    _focusedDay = focusedDay;
    if (state is CalendarSuccess) {
      emit(_buildSuccess((state as CalendarSuccess).events));
    }
  }

  void changePage(DateTime focusedDay) {
    _focusedDay = focusedDay;
    if (state is CalendarSuccess) {
      emit(_buildSuccess((state as CalendarSuccess).events));
    }
  }

  void changeFormat(CalendarFormat format) {
    _calendarFormat = format;
    if (state is CalendarSuccess) {
      emit(_buildSuccess((state as CalendarSuccess).events));
    }
  }

  void filterByChild(String? childId) {
    _selectedChildId = childId;
    if (state is CalendarSuccess) {
      emit(_buildSuccess((state as CalendarSuccess).events));
    }
  }

  Future<void> addReminder(NewCalendarReminder reminder) async {
    if (state is CalendarLoading ||
        (state is CalendarSuccess && (state as CalendarSuccess).isSubmitting)) {
      return;
    }

    final currentEvents = state is CalendarSuccess
        ? (state as CalendarSuccess).events
        : <CalendarEvent>[];
    if (state is CalendarSuccess) {
      emit(_buildSuccess(currentEvents, isSubmitting: true));
    }

    try {
      final created = await _repo.addReminder(reminder);
      _selectedDay = created.startTime;
      _focusedDay = created.startTime;
      emit(
        _buildSuccess([
          ...currentEvents,
          created,
        ], feedbackMessage: 'Reminder saved to calendar!'),
      );
    } catch (e) {
      emit(_buildSuccess(currentEvents, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> deleteReminder(String eventId) async {
    if (state is! CalendarSuccess) return;
    final current = state as CalendarSuccess;
    if (current.isSubmitting) return;

    emit(_buildSuccess(current.events, isSubmitting: true));
    try {
      await _repo.deleteReminder(eventId);
      final updatedEvents = current.events
          .where((e) => e.id != eventId)
          .toList();
      emit(_buildSuccess(updatedEvents, feedbackMessage: 'Reminder deleted.'));
    } catch (e) {
      emit(_buildSuccess(current.events, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> snoozeAiTask(String eventId, Duration duration) async {
    if (state is! CalendarSuccess) return;
    final current = state as CalendarSuccess;
    if (current.isSubmitting) return;

    emit(_buildSuccess(current.events, isSubmitting: true));
    try {
      final snoozed = await _repo.snoozeAiTask(
        eventId: eventId,
        duration: duration,
      );
      final updated = current.events
          .map((e) => e.id == eventId ? snoozed : e)
          .toList();
      emit(_buildSuccess(updated));
    } catch (e) {
      emit(_buildSuccess(current.events, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> toggleComplete(String eventId, String childId) async {
    if (state is! CalendarSuccess) return;
    final current = state as CalendarSuccess;
    if (current.isSubmitting) return;

    emit(_buildSuccess(current.events, isSubmitting: true));
    try {
      final updated = await _repo.completeEvent(
        eventId: eventId,
        childId: childId,
      );
      final events = current.events
          .map((e) => e.id == eventId ? updated : e)
          .toList();
      emit(
        _buildSuccess(
          events,
          feedbackMessage: updated.isCompleted
              ? 'Event marked completed!'
              : 'Event marked incomplete.',
        ),
      );
    } catch (e) {
      emit(_buildSuccess(current.events, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> approveReschedule(String eventId) async {
    if (state is! CalendarSuccess) return;
    final current = state as CalendarSuccess;
    if (current.isSubmitting) return;

    emit(_buildSuccess(current.events, isSubmitting: true));
    try {
      final updated = await _repo.approveReschedule(eventId);
      final events = current.events
          .map((e) => e.id == eventId ? updated : e)
          .toList();
      emit(
        _buildSuccess(
          events,
          feedbackMessage: 'Reschedule approved! Calendar updated.',
        ),
      );
    } catch (e) {
      emit(_buildSuccess(current.events, errorMessage: cleanErrorMessage(e)));
    }
  }

  Future<void> declineReschedule(String eventId) async {
    if (state is! CalendarSuccess) return;
    final current = state as CalendarSuccess;
    if (current.isSubmitting) return;

    emit(_buildSuccess(current.events, isSubmitting: true));
    try {
      final updated = await _repo.declineReschedule(eventId);
      final events = current.events
          .map((e) => e.id == eventId ? updated : e)
          .toList();
      emit(
        _buildSuccess(
          events,
          feedbackMessage: 'Reschedule declined. Kept original time.',
        ),
      );
    } catch (e) {
      emit(_buildSuccess(current.events, errorMessage: cleanErrorMessage(e)));
    }
  }
}
