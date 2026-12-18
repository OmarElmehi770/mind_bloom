import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/domain/semantic_types.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/features/activities/data/datasources/activities_remote_data_source.dart';
import 'package:mommies_groub/features/activities/data/models/activity_models.dart';
import 'package:mommies_groub/features/calendar/data/datasources/calendar_remote_data_source.dart';
import 'package:mommies_groub/features/calendar/data/datasources/hybrid_calendar_remote_data_source.dart';
import 'package:mommies_groub/features/calendar/data/models/calendar_event_model.dart';
import 'package:mommies_groub/features/specialists/data/datasources/specialists_remote_data_source.dart';
import 'package:mommies_groub/features/specialists/data/models/booking_model.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';

class MockLocalCalendar extends Mock implements CalendarRemoteDataSourceImpl {}

class MockSpecialistsRemote extends Mock implements SpecialistsRemoteDataSource {}

class MockActivitiesRemote extends Mock implements ActivitiesRemoteDataSource {}

void main() {
  late MockLocalCalendar mockLocal;
  late MockSpecialistsRemote mockSpecialists;
  late MockActivitiesRemote mockActivities;
  late HybridCalendarRemoteDataSource hybrid;

  setUp(() {
    mockLocal = MockLocalCalendar();
    mockSpecialists = MockSpecialistsRemote();
    mockActivities = MockActivitiesRemote();
    hybrid = HybridCalendarRemoteDataSource(
      mock: mockLocal,
      specialists: mockSpecialists,
      activities: mockActivities,
    );
  });

  test('getEvents merges backend appointments & assigned activities with local reminders/games', () async {
    when(() => mockLocal.getEvents(childId: any(named: 'childId'), date: any(named: 'date')))
        .thenAnswer((_) async => [
              CalendarEventModel(
                id: 'rem-1',
                childId: 'child-1',
                childName: 'Liam',
                type: CalendarEntryType.reminder,
                title: 'Pack water bottle',
                description: 'Personal reminder',
                startTime: DateTime(2026, 11, 25, 8, 0),
                endTime: DateTime(2026, 11, 25, 8, 15),
              ),
              CalendarEventModel(
                id: 'evt-mock-apt', // mock appointment should be filtered out
                childId: 'child-1',
                childName: 'Liam',
                type: CalendarEntryType.appointment,
                title: 'Stale Mock Appointment',
                description: 'Should not appear',
                startTime: DateTime(2026, 11, 25, 9, 0),
                endTime: DateTime(2026, 11, 25, 9, 30),
              ),
            ]);

    when(() => mockSpecialists.getBookings(childId: any(named: 'childId')))
        .thenAnswer((_) async => [
              BookingModel(
                id: 'booking-1',
                specialistId: 'spec-1',
                specialistName: 'Dr. Ahmed Fathy',
                specialistTitle: 'Pediatric Psychology',
                specialistAvatarInitials: 'AF',
                childId: 'child-1',
                childName: 'Liam Bennett',
                dateTime: DateTime(2026, 11, 25, 13, 0),
                format: 'telehealth',
                feeEgp: 330,
                paymentMethod: 'Vodafone Cash',
                paymentStatus: PaymentStatus.escrowHeld,
                status: BookingStatus.confirmed,
              ),
              BookingModel(
                id: 'booking-cancelled',
                specialistId: 'spec-1',
                specialistName: 'Dr. Ahmed Fathy',
                specialistTitle: 'Pediatric Psychology',
                specialistAvatarInitials: 'AF',
                childId: 'child-1',
                childName: 'Liam Bennett',
                dateTime: DateTime(2026, 11, 25, 11, 0),
                format: 'telehealth',
                feeEgp: 330,
                paymentMethod: 'Vodafone Cash',
                paymentStatus: PaymentStatus.refunded,
                status: BookingStatus.cancelled,
              ),
            ]);

    when(() => mockActivities.fetchAllTasks()).thenAnswer((_) async => [
          ActivityTaskModel(
            id: 'assignment-2',
            childId: 'child-1',
            childName: 'Liam Bennett',
            title: 'Emotion cards',
            source: 'Specialist Plan',
            assignedBy: 'Dr. Ahmed Fathy',
            instructions: 'Name feelings',
            category: 'Social-Emotional',
            dueDate: DateTime(2026, 11, 25, 16, 0),
            isCompleted: false,
            frequency: '3 times per week',
            durationMinutes: 15,
          ),
        ]);

    final events = await hybrid.getEvents();

    expect(events.length, 3);
    expect(events[0].id, 'rem-1');
    expect(events[0].type, CalendarEntryType.reminder);
    expect(events[1].id, 'bk_booking-1');
    expect(events[1].type, CalendarEntryType.appointment);
    expect(events[2].id, 'act_assignment-2');
    expect(events[2].type, CalendarEntryType.aiTask);
  });

  test('completeEvent routes act_ events to backend ActivitiesRemoteDataSource', () async {
    when(() => mockActivities.markTaskComplete('assignment-2')).thenAnswer((_) async => ActivityTaskModel(
          id: 'assignment-2',
          childId: 'child-1',
          childName: 'Liam Bennett',
          title: 'Emotion cards',
          source: 'Specialist Plan',
          assignedBy: 'Dr. Ahmed Fathy',
          instructions: 'Name feelings',
          category: 'Social-Emotional',
          dueDate: DateTime(2026, 11, 25, 16, 0),
          isCompleted: true,
          status: 'COMPLETED',
        ));

    final completed = await hybrid.completeEvent(
      eventId: 'act_assignment-2',
      childId: 'child-1',
    );

    verify(() => mockActivities.markTaskComplete('assignment-2')).called(1);
    expect(completed.isCompleted, isTrue);
  });

  test('getEvents remains resilient when backend calls fail before login', () async {
    when(() => mockLocal.getEvents(childId: any(named: 'childId'), date: any(named: 'date')))
        .thenAnswer((_) async => [
              CalendarEventModel(
                id: 'rem-1',
                childId: 'child-1',
                childName: 'Liam',
                type: CalendarEntryType.reminder,
                title: 'Local reminder',
                description: '',
                startTime: DateTime(2026, 11, 25, 8, 0),
                endTime: DateTime(2026, 11, 25, 8, 15),
              ),
            ]);
    when(() => mockSpecialists.getBookings(childId: any(named: 'childId')))
        .thenThrow(const AuthException('Unauthorized'));
    when(() => mockActivities.fetchAllTasks())
        .thenThrow(const ServerException('Offline'));

    final events = await hybrid.getEvents();

    expect(events.length, 1);
    expect(events.first.id, 'rem-1');
  });
}
