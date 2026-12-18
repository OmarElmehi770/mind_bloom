import 'package:equatable/equatable.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/calendar_event.dart';

enum CalendarStatus { initial, loading, success, failure }

class CalendarState extends Equatable {
  const CalendarState({
    this.status = CalendarStatus.initial,
    this.events = const [],
    required this.selectedDay,
    required this.focusedDay,
    this.calendarFormat = CalendarFormat.month,
    this.selectedChildId,
    this.errorMessage,
    this.feedbackMessage,
  });

  final CalendarStatus status;
  final List<CalendarEvent> events;
  final DateTime selectedDay;
  final DateTime focusedDay;
  final CalendarFormat calendarFormat;
  final String? selectedChildId;
  final String? errorMessage;
  final String? feedbackMessage;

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

  CalendarState copyWith({
    CalendarStatus? status,
    List<CalendarEvent>? events,
    DateTime? selectedDay,
    DateTime? focusedDay,
    CalendarFormat? calendarFormat,
    String? selectedChildId,
    bool clearChildFilter = false,
    String? errorMessage,
    String? feedbackMessage,
  }) {
    return CalendarState(
      status: status ?? this.status,
      events: events ?? this.events,
      selectedDay: selectedDay ?? this.selectedDay,
      focusedDay: focusedDay ?? this.focusedDay,
      calendarFormat: calendarFormat ?? this.calendarFormat,
      selectedChildId:
          clearChildFilter ? null : (selectedChildId ?? this.selectedChildId),
      errorMessage: errorMessage,
      feedbackMessage: feedbackMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        events,
        selectedDay,
        focusedDay,
        calendarFormat,
        selectedChildId,
        errorMessage,
        feedbackMessage,
      ];
}
