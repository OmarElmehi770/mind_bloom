import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:mommies_groub/core/utils/app_types.dart';
import 'package:mommies_groub/features/calendar/domain/entities/calendar_event.dart';
import 'package:mommies_groub/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:mommies_groub/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:mommies_groub/features/calendar/presentation/bloc/calendar_bloc_event.dart';
import 'package:mommies_groub/features/calendar/presentation/bloc/calendar_state.dart';

class MockCalendarRepository extends Mock implements CalendarRepository {}

void main() {
  late MockCalendarRepository mockRepo;
  late CalendarBloc bloc;

  final testDate = DateTime(2026, 11, 21, 10, 0);

  final testAppointment = CalendarEvent(
    id: 'evt_1',
    childId: 'c_adam',
    childName: 'Adam',
    type: CalendarEntryType.appointment,
    title: 'Speech Therapy Evaluation',
    description: 'Clinic session',
    startTime: testDate,
    endTime: testDate.add(const Duration(minutes: 45)),
    isCompleted: false,
    isReschedulePending: true,
    proposedNewTime: testDate.add(const Duration(hours: 3)),
  );

  final testAiTask = CalendarEvent(
    id: 'evt_2',
    childId: 'c_adam',
    childName: 'Adam',
    type: CalendarEntryType.aiTask,
    title: 'Joint Attention Mirror Play',
    description: 'AI-assigned routine',
    startTime: testDate.add(const Duration(hours: 1)),
    endTime: testDate.add(const Duration(hours: 1, minutes: 15)),
    isCompleted: false,
  );

  setUpAll(() {
    registerFallbackValue(NewCalendarReminder(
      childId: 'c_adam',
      childName: 'Adam',
      title: 'Reminder',
      startTime: testDate,
    ));
  });

  setUp(() {
    mockRepo = MockCalendarRepository();
    bloc = CalendarBloc(mockRepo, initialDay: testDate);
  });

  tearDown(() => bloc.close());

  group('CalendarBloc', () {
    test('initial state defaults to selectedDay and empty events', () {
      expect(bloc.state.status, CalendarStatus.initial);
      expect(bloc.state.events, isEmpty);
      expect(bloc.state.calendarFormat, CalendarFormat.month);
      expect(bloc.state.selectedDay.day, testDate.day);
    });

    test('CalendarEventsLoaded fetches events and updates state', () async {
      when(() => mockRepo.getEvents()).thenAnswer((_) async => [testAppointment, testAiTask]);

      final done = bloc.stream.firstWhere((s) => s.status == CalendarStatus.success);
      bloc.add(const CalendarEventsLoaded());
      await done;

      expect(bloc.state.status, CalendarStatus.success);
      expect(bloc.state.events.length, 2);
      expect(bloc.state.selectedDayEvents.length, 2);
    });

    test('CalendarDaySelected updates selectedDay and focusedDay', () async {
      final nextDay = DateTime(2026, 11, 22);
      final done = bloc.stream.first;
      bloc.add(CalendarDaySelected(nextDay, nextDay));
      await done;

      expect(bloc.state.selectedDay, nextDay);
      expect(bloc.state.focusedDay, nextDay);
    });

    test('CalendarChildFilterChanged updates selectedChildId and filters events', () async {
      when(() => mockRepo.getEvents()).thenAnswer((_) async => [testAppointment, testAiTask]);
      final loaded = bloc.stream.firstWhere((s) => s.status == CalendarStatus.success);
      bloc.add(const CalendarEventsLoaded());
      await loaded;

      var next = bloc.stream.first;
      bloc.add(const CalendarChildFilterChanged('c_adam'));
      await next;
      expect(bloc.state.selectedChildId, 'c_adam');
      expect(bloc.state.selectedDayEvents.length, 2);

      next = bloc.stream.first;
      bloc.add(const CalendarChildFilterChanged('c_lina'));
      await next;
      expect(bloc.state.selectedChildId, 'c_lina');
      expect(bloc.state.selectedDayEvents.length, 0);

      next = bloc.stream.first;
      bloc.add(const CalendarChildFilterChanged(null));
      await next;
      expect(bloc.state.selectedChildId, isNull);
      expect(bloc.state.selectedDayEvents.length, 2);
    });

    test('CalendarReminderAdded adds event to state', () async {
      final newReminder = CalendarEvent(
        id: 'rem_1',
        childId: 'c_adam',
        childName: 'Adam',
        type: CalendarEntryType.reminder,
        title: 'Give Vitamin D',
        description: 'Evening drops',
        startTime: testDate,
        endTime: testDate.add(const Duration(minutes: 15)),
      );

      when(() => mockRepo.addReminder(any())).thenAnswer((_) async => newReminder);

      final done = bloc.stream.first;
      bloc.add(CalendarReminderAdded(
        NewCalendarReminder(
          childId: 'c_adam',
          childName: 'Adam',
          title: 'Give Vitamin D',
          startTime: testDate,
        ),
      ));
      await done;

      expect(bloc.state.events.length, 1);
      expect(bloc.state.events.first.title, 'Give Vitamin D');
    });

    test('CalendarReminderDeleted removes event from state', () async {
      when(() => mockRepo.getEvents()).thenAnswer((_) async => [testAppointment]);
      final loaded = bloc.stream.firstWhere((s) => s.status == CalendarStatus.success);
      bloc.add(const CalendarEventsLoaded());
      await loaded;
      expect(bloc.state.events.length, 1);

      when(() => mockRepo.deleteReminder('evt_1')).thenAnswer((_) async {});

      final deleted = bloc.stream.first;
      bloc.add(const CalendarReminderDeleted('evt_1'));
      await deleted;
      expect(bloc.state.events, isEmpty);
    });

    test('CalendarAiTaskSnoozed updates event in state', () async {
      when(() => mockRepo.getEvents()).thenAnswer((_) async => [testAiTask]);
      final loaded = bloc.stream.firstWhere((s) => s.status == CalendarStatus.success);
      bloc.add(const CalendarEventsLoaded());
      await loaded;

      final snoozed = testAiTask.copyWith(
        startTime: testAiTask.startTime.add(const Duration(hours: 1)),
      );
      when(() => mockRepo.snoozeAiTask(
            eventId: 'evt_2',
            duration: const Duration(hours: 1),
          )).thenAnswer((_) async => snoozed);

      final done = bloc.stream.first;
      bloc.add(const CalendarAiTaskSnoozed('evt_2', Duration(hours: 1)));
      await done;
      expect(bloc.state.events.first.startTime, snoozed.startTime);
    });

    test('CalendarRescheduleApproved updates event in state', () async {
      when(() => mockRepo.getEvents()).thenAnswer((_) async => [testAppointment]);
      final loaded = bloc.stream.firstWhere((s) => s.status == CalendarStatus.success);
      bloc.add(const CalendarEventsLoaded());
      await loaded;

      final approved = testAppointment.copyWith(
        startTime: testAppointment.proposedNewTime,
        isReschedulePending: false,
        proposedNewTime: null,
      );
      when(() => mockRepo.approveReschedule('evt_1')).thenAnswer((_) async => approved);

      final done = bloc.stream.first;
      bloc.add(const CalendarRescheduleApproved('evt_1'));
      await done;
      expect(bloc.state.events.first.isReschedulePending, isFalse);
    });

    test('CalendarRescheduleDeclined clears pending reschedule in state', () async {
      when(() => mockRepo.getEvents()).thenAnswer((_) async => [testAppointment]);
      final loaded = bloc.stream.firstWhere((s) => s.status == CalendarStatus.success);
      bloc.add(const CalendarEventsLoaded());
      await loaded;

      final declined = testAppointment.copyWith(
        isReschedulePending: false,
        proposedNewTime: null,
      );
      when(() => mockRepo.declineReschedule('evt_1')).thenAnswer((_) async => declined);

      final done = bloc.stream.first;
      bloc.add(const CalendarRescheduleDeclined('evt_1'));
      await done;
      expect(bloc.state.events.first.isReschedulePending, isFalse);
    });
  });
}
