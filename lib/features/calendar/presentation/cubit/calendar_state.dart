import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/calendar_event.dart';

abstract class CalendarState {}

class CalendarInitial extends CalendarState {}

class CalendarLoading extends CalendarState {}

class CalendarSuccess extends CalendarState {
  final List<CalendarEvent> events;
  final DateTime selectedDay;
  final DateTime focusedDay;
  final CalendarFormat calendarFormat;
  final String? selectedChildId;
  final bool isSubmitting;
  final String? feedbackMessage;
  final String? errorMessage;

  CalendarSuccess({
    required this.events,
    required this.selectedDay,
    required this.focusedDay,
    this.calendarFormat = CalendarFormat.month,
    this.selectedChildId,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.errorMessage,
  });

  /// Returns events filtered by the active child filter and matching the given day.
  List<CalendarEvent> eventsForDay(DateTime day) {
    return events.where((e) {
      if (selectedChildId != null && e.childId != selectedChildId) {
        return false;
      }
      return e.startTime.year == day.year &&
          e.startTime.month == day.month &&
          e.startTime.day == day.day;
    }).toList();
  }

  /// Events scheduled on the currently selected calendar day.
  List<CalendarEvent> get selectedDayEvents => eventsForDay(selectedDay);
}

class CalendarError extends CalendarState {
  final String message;
  CalendarError({required this.message});
}
