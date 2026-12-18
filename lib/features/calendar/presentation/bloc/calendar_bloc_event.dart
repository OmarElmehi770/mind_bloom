import 'package:equatable/equatable.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/calendar_event.dart';

sealed class CalendarBlocEvent extends Equatable {
  const CalendarBlocEvent();

  @override
  List<Object?> get props => [];
}

final class CalendarEventsLoaded extends CalendarBlocEvent {
  const CalendarEventsLoaded();
}

final class CalendarDaySelected extends CalendarBlocEvent {
  const CalendarDaySelected(this.selectedDay, this.focusedDay);

  final DateTime selectedDay;
  final DateTime focusedDay;

  @override
  List<Object?> get props => [selectedDay, focusedDay];
}

final class CalendarPageChanged extends CalendarBlocEvent {
  const CalendarPageChanged(this.focusedDay);

  final DateTime focusedDay;

  @override
  List<Object?> get props => [focusedDay];
}

final class CalendarFormatChanged extends CalendarBlocEvent {
  const CalendarFormatChanged(this.format);

  final CalendarFormat format;

  @override
  List<Object?> get props => [format];
}

final class CalendarChildFilterChanged extends CalendarBlocEvent {
  const CalendarChildFilterChanged(this.childId);

  final String? childId;

  @override
  List<Object?> get props => [childId];
}

final class CalendarReminderAdded extends CalendarBlocEvent {
  const CalendarReminderAdded(this.reminder);

  final NewCalendarReminder reminder;

  @override
  List<Object?> get props => [reminder];
}

final class CalendarReminderDeleted extends CalendarBlocEvent {
  const CalendarReminderDeleted(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

final class CalendarAiTaskSnoozed extends CalendarBlocEvent {
  const CalendarAiTaskSnoozed(this.eventId, this.duration);

  final String eventId;
  final Duration duration;

  @override
  List<Object?> get props => [eventId, duration];
}

final class CalendarEventCompletionToggled extends CalendarBlocEvent {
  const CalendarEventCompletionToggled(this.eventId, this.childId);

  final String eventId;
  final String childId;

  @override
  List<Object?> get props => [eventId, childId];
}

final class CalendarRescheduleApproved extends CalendarBlocEvent {
  const CalendarRescheduleApproved(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}

final class CalendarRescheduleDeclined extends CalendarBlocEvent {
  const CalendarRescheduleDeclined(this.eventId);

  final String eventId;

  @override
  List<Object?> get props => [eventId];
}
