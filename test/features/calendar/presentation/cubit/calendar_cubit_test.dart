import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/calendar/domain/entities/calendar_event.dart';
import 'package:mommies_groub/features/calendar/domain/usecases/calendar_usecases.dart';
import 'package:mommies_groub/features/calendar/presentation/cubit/calendar_cubit.dart';
import 'package:mommies_groub/features/calendar/presentation/cubit/calendar_state.dart';

class MockGetCalendarEventsUseCase extends Mock implements GetCalendarEventsUseCase {}
class MockAddReminderUseCase extends Mock implements AddReminderUseCase {}
class MockDeleteReminderUseCase extends Mock implements DeleteReminderUseCase {}
class MockSnoozeAiTaskUseCase extends Mock implements SnoozeAiTaskUseCase {}
class MockCompleteCalendarEventUseCase extends Mock implements CompleteCalendarEventUseCase {}
class MockApproveRescheduleUseCase extends Mock implements ApproveRescheduleUseCase {}
class MockDeclineRescheduleUseCase extends Mock implements DeclineRescheduleUseCase {}

void main() {
  late MockGetCalendarEventsUseCase mockGetEvents;
  late MockAddReminderUseCase mockAddReminder;
  late MockDeleteReminderUseCase mockDeleteReminder;
  late MockSnoozeAiTaskUseCase mockSnoozeAiTask;
  late MockCompleteCalendarEventUseCase mockCompleteEvent;
  late MockApproveRescheduleUseCase mockApproveReschedule;
  late MockDeclineRescheduleUseCase mockDeclineReschedule;
  late CalendarCubit cubit;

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
    registerFallbackValue(const GetCalendarEventsParams());
    registerFallbackValue(NewCalendarReminder(
      childId: 'c_adam',
      childName: 'Adam',
      title: 'Reminder',
      startTime: testDate,
    ));
    registerFallbackValue(SnoozeAiTaskParams(eventId: 'evt_2', duration: Duration.zero));
    registerFallbackValue(const CompleteCalendarEventParams(eventId: 'evt_1', childId: 'c_adam'));
  });

  setUp(() {
    mockGetEvents = MockGetCalendarEventsUseCase();
    mockAddReminder = MockAddReminderUseCase();
    mockDeleteReminder = MockDeleteReminderUseCase();
    mockSnoozeAiTask = MockSnoozeAiTaskUseCase();
    mockCompleteEvent = MockCompleteCalendarEventUseCase();
    mockApproveReschedule = MockApproveRescheduleUseCase();
    mockDeclineReschedule = MockDeclineRescheduleUseCase();

    cubit = CalendarCubit(
      getCalendarEvents: mockGetEvents,
      addReminder: mockAddReminder,
      deleteReminder: mockDeleteReminder,
      snoozeAiTaskUseCase: mockSnoozeAiTask,
      completeEvent: mockCompleteEvent,
      approveRescheduleUseCase: mockApproveReschedule,
      declineRescheduleUseCase: mockDeclineReschedule,
      initialDay: testDate,
    );
  });

  tearDown(() => cubit.close());

  group('CalendarCubit', () {
    test('initial state defaults to selectedDay and empty events', () {
      expect(cubit.state.status, CalendarStatus.initial);
      expect(cubit.state.events, isEmpty);
      expect(cubit.state.calendarFormat, CalendarFormat.month);
      expect(cubit.state.selectedDay.day, testDate.day);
    });

    test('loadEvents fetches events and updates state', () async {
      when(() => mockGetEvents.call(any())).thenAnswer((_) async => Ok([testAppointment, testAiTask]));

      await cubit.loadEvents();

      expect(cubit.state.status, CalendarStatus.success);
      expect(cubit.state.events.length, 2);
      expect(cubit.state.selectedDayEvents.length, 2);
    });

    test('onDaySelected updates selectedDay and focusedDay', () {
      final nextDay = DateTime(2026, 11, 22);
      cubit.onDaySelected(nextDay, nextDay);

      expect(cubit.state.selectedDay, nextDay);
      expect(cubit.state.focusedDay, nextDay);
    });

    test('onChildFilterChanged updates selectedChildId and filters events', () async {
      when(() => mockGetEvents.call(any())).thenAnswer((_) async => Ok([testAppointment, testAiTask]));
      await cubit.loadEvents();

      cubit.onChildFilterChanged('c_adam');
      expect(cubit.state.selectedChildId, 'c_adam');
      expect(cubit.state.selectedDayEvents.length, 2);

      cubit.onChildFilterChanged('c_lina');
      expect(cubit.state.selectedChildId, 'c_lina');
      expect(cubit.state.selectedDayEvents.length, 0);

      cubit.onChildFilterChanged(null);
      expect(cubit.state.selectedChildId, isNull);
      expect(cubit.state.selectedDayEvents.length, 2);
    });

    test('createReminder adds event to state', () async {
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

      when(() => mockAddReminder.call(any())).thenAnswer((_) async => Ok(newReminder));

      final ok = await cubit.createReminder(
        NewCalendarReminder(
          childId: 'c_adam',
          childName: 'Adam',
          title: 'Give Vitamin D',
          startTime: testDate,
        ),
      );

      expect(ok, isTrue);
      expect(cubit.state.events.length, 1);
      expect(cubit.state.events.first.title, 'Give Vitamin D');
    });

    test('deletePersonalReminder removes event from state', () async {
      when(() => mockGetEvents.call(any())).thenAnswer((_) async => Ok([testAppointment]));
      await cubit.loadEvents();
      expect(cubit.state.events.length, 1);

      when(() => mockDeleteReminder.call('evt_1')).thenAnswer((_) async => const Ok(null));

      final ok = await cubit.deletePersonalReminder('evt_1');
      expect(ok, isTrue);
      expect(cubit.state.events, isEmpty);
    });

    test('snoozeAiTask updates event in state', () async {
      when(() => mockGetEvents.call(any())).thenAnswer((_) async => Ok([testAiTask]));
      await cubit.loadEvents();

      final snoozed = testAiTask.copyWith(
        startTime: testAiTask.startTime.add(const Duration(hours: 1)),
      );
      when(() => mockSnoozeAiTask.call(any())).thenAnswer((_) async => Ok(snoozed));

      final ok = await cubit.snoozeAiTask('evt_2', const Duration(hours: 1));
      expect(ok, isTrue);
      expect(cubit.state.events.first.startTime, snoozed.startTime);
    });

    test('approveReschedule updates event in state', () async {
      when(() => mockGetEvents.call(any())).thenAnswer((_) async => Ok([testAppointment]));
      await cubit.loadEvents();

      final approved = testAppointment.copyWith(
        startTime: testAppointment.proposedNewTime,
        isReschedulePending: false,
        proposedNewTime: null,
      );
      when(() => mockApproveReschedule.call('evt_1')).thenAnswer((_) async => Ok(approved));

      final ok = await cubit.approveReschedule('evt_1');
      expect(ok, isTrue);
      expect(cubit.state.events.first.isReschedulePending, isFalse);
    });

    test('declineReschedule clears pending reschedule in state', () async {
      when(() => mockGetEvents.call(any())).thenAnswer((_) async => Ok([testAppointment]));
      await cubit.loadEvents();

      final declined = testAppointment.copyWith(
        isReschedulePending: false,
        proposedNewTime: null,
      );
      when(() => mockDeclineReschedule.call('evt_1')).thenAnswer((_) async => Ok(declined));

      final ok = await cubit.declineReschedule('evt_1');
      expect(ok, isTrue);
      expect(cubit.state.events.first.isReschedulePending, isFalse);
    });
  });
}
