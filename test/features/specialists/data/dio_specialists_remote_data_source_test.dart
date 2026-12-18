import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/error/exceptions.dart';
import 'package:mommies_groub/core/network/auth_interceptor.dart';
import 'package:mommies_groub/core/network/dio_client.dart';
import 'package:mommies_groub/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mommies_groub/features/specialists/data/datasources/dio_specialists_remote_data_source.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/specialists/domain/entities/specialist.dart';
import 'package:mommies_groub/features/specialists/domain/repositories/specialists_repository.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

ResponseBody _jsonResponse(Map<String, dynamic> body, int statusCode) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late MockHttpClientAdapter adapter;
  late MockAuthLocalDataSource local;
  late DioClient client;
  late DioSpecialistsRemoteDataSource dataSource;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: ''));
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    local = MockAuthLocalDataSource();
    when(() => local.readToken()).thenAnswer((_) async => 'jwt_mother_1');
    when(() => local.clear()).thenAnswer((_) async {});

    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'))
      ..httpClientAdapter = adapter;
    client = DioClient(
      authInterceptor: AuthInterceptor(local),
      dio: dio,
    );
    dataSource = DioSpecialistsRemoteDataSource(client);
  });

  test('getSpecialists parses paginated { items } and maps backend fields', () async {
    RequestOptions? captured;
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      captured = invocation.positionalArguments[0] as RequestOptions;
      return _jsonResponse({
        'success': true,
        'data': {
          'items': [
            {
              'id': 'spec-1',
              'fullName': 'Dr. Amelia Grant',
              'specialty': 'Pediatric Psychology',
              'specialties': ['Pediatric Psychology', 'Child Development'],
              'bio': 'Child development specialist.',
              'profileImageUrl': 'https://example.test/spec1.png',
              'yearsExperience': 12,
              'consultationFee': 330,
              'verificationStatus': 'VERIFIED',
            },
            {
              'id': 'spec-4',
              'fullName': 'Dr. Samir Nour',
              'specialty': 'Child Psychiatry',
              'specialties': ['Child Psychiatry'],
              'bio': 'Child psychiatrist.',
              'yearsExperience': 15,
              'consultationFee': 500,
              'verificationStatus': 'PENDING',
            },
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 2, 'totalPages': 1},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final results = await dataSource.getSpecialists(
      query: 'Amelia',
      specialty: 'Pediatric Psychology',
      maxFee: 400,
    );

    expect(captured?.path, '/mother/specialists');
    expect(captured?.queryParameters['search'], 'Amelia');
    expect(captured?.queryParameters['specialty'], 'Pediatric Psychology');
    expect(results.length, 1);

    final spec = results.first.toEntity();
    expect(spec.name, 'Dr. Amelia Grant');
    expect(spec.feeEgp, 330);
    expect(spec.isVerified, isTrue);
    expect(spec.profileImageUrl, 'https://example.test/spec1.png');
    expect(spec.specialties, ['Pediatric Psychology', 'Child Development']);
  });

  test('getSpecialistById fetches detail + slots and maps availability & startAt', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      if (req.path.endsWith('/slots')) {
        return _jsonResponse({
          'success': true,
          'data': {
            'from': '2026-11-22',
            'to': '2026-12-02',
            'durationMinutes': 30,
            'slots': [
              {
                'id': '2026-11-23T09:00:00.000Z',
                'startAt': '2026-11-23T09:00:00.000Z',
                'endAt': '2026-11-23T09:30:00.000Z',
                'durationMinutes': 30,
              },
            ],
          },
          'message': 'Request completed successfully',
        }, 200);
      }

      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'spec-1',
          'fullName': 'Dr. Amelia Grant',
          'specialty': 'Pediatric Psychology',
          'specialties': ['Pediatric Psychology'],
          'bio': 'Experienced clinician.',
          'yearsExperience': 12,
          'consultationFee': 330,
          'verificationStatus': 'VERIFIED',
          'availability': [
            {
              'id': 'av-1',
              'dayOfWeek': 2,
              'startTime': '09:00',
              'endTime': '17:00',
              'status': 'ACTIVE',
            },
          ],
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final specialist = (await dataSource.getSpecialistById('spec-1')).toEntity();

    expect(specialist.id, 'spec-1');
    expect(specialist.availability.length, 1);
    expect(specialist.availability.first.isActive, isTrue);
    expect(specialist.availableSlots.length, 1);
    expect(specialist.availableSlots.first.format, 'both');
    expect(specialist.availableSlots.first.durationMinutes, 30);
    expect(
      specialist.availableSlots.first.dateTime,
      DateTime.parse('2026-11-23T09:00:00.000Z'),
    );
    expect(
      specialist.availableSlots.first.endDateTime,
      DateTime.parse('2026-11-23T09:30:00.000Z'),
    );
    expect(
      specialist.availableSlots.first.formattedTimeRange,
      '9:00 AM – 9:30 AM',
    );
  });

  test('SpecialistSlot.formatTime12h formats AM/PM and start–end ranges accurately', () {
    final slotMidnight = SpecialistSlot(
      id: 's1',
      dateTime: DateTime.utc(2026, 11, 22, 0, 0),
      endDateTime: DateTime.utc(2026, 11, 22, 0, 30),
      format: 'both',
    );
    final slotNoon = SpecialistSlot(
      id: 's2',
      dateTime: DateTime.utc(2026, 11, 22, 12, 0),
      format: 'both',
      durationMinutes: 45,
    );
    final slotNight = SpecialistSlot(
      id: 's3',
      dateTime: DateTime.utc(2026, 11, 22, 23, 20),
      endDateTime: DateTime.utc(2026, 11, 22, 23, 50),
      format: 'both',
    );

    expect(slotMidnight.formattedTimeRange, '12:00 AM – 12:30 AM');
    expect(slotNoon.formattedTimeRange, '12:00 PM – 12:45 PM');
    expect(slotNight.formattedTimeRange, '11:20 PM – 11:50 PM');
    expect(
      SpecialistSlot.formatTime12h(DateTime.utc(2026, 11, 23, 20, 0)),
      '8:00 PM',
    );
  });

  test('createBooking posts appointment and returns PENDING booking', () async {
    final capturedRequests = <RequestOptions>[];
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      capturedRequests.add(req);
      if (req.path.endsWith('/consents')) {
        return _jsonResponse({
          'success': true,
          'data': {'id': 'consent-1'},
        }, 201);
      }
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'booking-new-1',
          'specialistId': 'spec-1',
          'childId': 'child-1',
          'status': 'PENDING',
          'scheduledAt': '2026-11-23T09:00:00.000Z',
          'durationMinutes': 30,
          'consultationType': 'ONLINE',
          'priceSnapshot': 330,
          'specialist': {
            'id': 'spec-1',
            'fullName': 'Dr. Amelia Grant',
            'specialty': 'Pediatric Psychology',
            'consultationFee': 330,
          },
          'child': {
            'id': 'child-1',
            'firstName': 'Liam',
            'lastName': 'Bennett',
            'fullName': 'Liam Bennett',
          },
        },
        'message': 'Request completed successfully',
      }, 201);
    });

    const specialist = Specialist(
      id: 'spec-1',
      name: 'Dr. Amelia Grant',
      title: 'Pediatric Psychology',
      specialty: 'Pediatric Psychology',
      rating: 4.9,
      reviewCount: 0,
      feeEgp: 330,
      isVerified: true,
      avatarInitials: 'AG',
      clinicLocation: 'Online',
      nextAvailable: 'Tomorrow',
      bio: 'Bio',
      languages: ['English'],
      sessionFormats: ['telehealth', 'in_person'],
      yearsExperience: 12,
    );

    final booking = (await dataSource.createBooking(
      CreateBookingParams(
        specialist: specialist,
        childId: 'child-1',
        childName: 'Liam Bennett',
        slot: SpecialistSlot(
          id: '2026-11-23T09:00:00.000Z',
          dateTime: DateTime.utc(2026, 11, 23, 9),
          format: 'both',
          durationMinutes: 30,
        ),
        format: 'telehealth',
        paymentMethod: 'Vodafone Cash',
        consentGranted: true,
        consentScope: {'milestones'},
      ),
    ))
        .toEntity();

    expect(capturedRequests, hasLength(2));
    expect(capturedRequests[0].method, 'POST');
    expect(capturedRequests[0].path, '/mother/appointments');
    expect(capturedRequests[0].data, {
      'childId': 'child-1',
      'specialistId': 'spec-1',
      'scheduledAt': '2026-11-23T09:00:00.000Z',
      'durationMinutes': 30,
      'consultationType': 'ONLINE',
      'reason': 'Mother portal booking for Liam Bennett',
      'meetingUrl': null,
    });
    expect(capturedRequests[1].method, 'POST');
    expect(capturedRequests[1].path, '/mother/children/child-1/consents');
    expect(capturedRequests[1].data, {'specialistId': 'spec-1'});
    expect(booking.status, BookingStatus.pending);
    expect(booking.specialistName, 'Dr. Amelia Grant');
    expect(booking.childName, 'Liam Bennett');
    expect(booking.feeEgp, 330);
    expect(booking.paymentMethod, 'Vodafone Cash');
    expect(booking.meetingLink, 'https://meet.jit.si/mindbloom-booking-new-1');
    expect(
      booking.resolvedMeetingUrl,
      'https://meet.jit.si/mindbloom-booking-new-1',
    );
  });

  test('createBooking surfaces 409 conflict codes as ValidationException', () async {
    for (final code in [
      'BOOKING_CONFLICT',
      'CHILD_BOOKING_CONFLICT',
      'SLOT_IN_PAST',
      'OUTSIDE_AVAILABILITY',
    ]) {
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
        return _jsonResponse({
          'success': false,
          'message': 'Slot conflict: $code',
          'error': {'code': code},
        }, 409);
      });

      const specialist = Specialist(
        id: 'spec-1',
        name: 'Dr. Amelia Grant',
        title: 'Pediatric Psychology',
        specialty: 'Pediatric Psychology',
        rating: 4.9,
        reviewCount: 0,
        feeEgp: 330,
        isVerified: true,
        avatarInitials: 'AG',
        clinicLocation: 'Online',
        nextAvailable: 'Tomorrow',
        bio: 'Bio',
        languages: ['English'],
        sessionFormats: ['telehealth'],
        yearsExperience: 12,
      );

      await expectLater(
        () => dataSource.createBooking(
          CreateBookingParams(
            specialist: specialist,
            childId: 'child-1',
            childName: 'Liam',
            slot: SpecialistSlot(
              id: 's1',
              dateTime: DateTime.utc(2026, 11, 23, 9),
              format: 'both',
            ),
            format: 'telehealth',
            paymentMethod: 'InstaPay',
            consentGranted: true,
            consentScope: const {'milestones'},
          ),
        ),
        throwsA(isA<ValidationException>()),
        reason: 'Expected ValidationException for $code',
      );
    }
  });

  test('getBookings merges upcoming and history and parses all 7 BookingStatus values', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final req = invocation.positionalArguments[0] as RequestOptions;
      if (req.path.endsWith('/upcoming')) {
        return _jsonResponse({
          'success': true,
          'data': [
            {
              'id': 'b-resched',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'RESCHEDULE_PENDING',
              'scheduledAt': '2026-11-25T13:00:00.000Z',
              'consultationType': 'IN_PERSON',
              'priceSnapshot': 250,
              'proposals': [
                {
                  'id': 'prop-1',
                  'proposedAt': '2026-11-26T15:00:00.000Z',
                  'status': 'PENDING',
                },
              ],
              'specialist': {'id': 'spec-1', 'fullName': 'Dr. Amelia Grant', 'specialty': 'Psych'},
              'child': {'id': 'child-1', 'firstName': 'Liam', 'lastName': 'Bennett'},
            },
            {
              'id': 'b-pending',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'PENDING',
              'scheduledAt': '2026-11-28T10:00:00.000Z',
              'consultationType': 'ONLINE',
            },
          ],
          'message': 'Request completed successfully',
        }, 200);
      }

      return _jsonResponse({
        'success': true,
        'data': {
          'items': [
            {
              'id': 'b-completed',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'COMPLETED',
              'scheduledAt': '2026-11-20T10:00:00.000Z',
              'consultationType': 'ONLINE',
              'completionNote': 'Session went great.',
            },
            {
              'id': 'b-rejected',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'REJECTED',
              'scheduledAt': '2026-11-19T10:00:00.000Z',
              'consultationType': 'ONLINE',
              'rejectionReason': 'Unavailable on holiday',
            },
            {
              'id': 'b-noshow',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'NO_SHOW',
              'scheduledAt': '2026-11-18T10:00:00.000Z',
              'consultationType': 'ONLINE',
            },
            {
              'id': 'b-cancelled',
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'CANCELLED',
              'scheduledAt': '2026-11-17T10:00:00.000Z',
              'consultationType': 'ONLINE',
              'cancellationReason': 'Schedule changed',
            },
            {
              'id': 'b-resched', // duplicate id should be deduplicated
              'specialistId': 'spec-1',
              'childId': 'child-1',
              'status': 'RESCHEDULE_PENDING',
              'scheduledAt': '2026-11-25T13:00:00.000Z',
              'consultationType': 'IN_PERSON',
            },
          ],
          'pagination': {'page': 1, 'limit': 50, 'total': 5, 'totalPages': 1},
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final bookings = (await dataSource.getBookings()).map((m) => m.toEntity()).toList();

    expect(bookings.length, 6);
    expect(bookings[0].status, BookingStatus.pendingReschedule);
    expect(bookings[0].format, 'in_person');
    expect(bookings[0].proposedNewTime, DateTime.parse('2026-11-26T15:00:00.000Z'));
    expect(bookings[1].status, BookingStatus.pending);
    expect(bookings[1].isUpcoming, isTrue);
    expect(bookings[2].status, BookingStatus.completed);
    expect(bookings[2].completionNote, 'Session went great.');
    expect(bookings[3].status, BookingStatus.rejected);
    expect(bookings[3].rejectionReason, 'Unavailable on holiday');
    expect(bookings[4].status, BookingStatus.noShow);
    expect(bookings[5].status, BookingStatus.cancelled);
    expect(bookings[5].cancellationReason, 'Schedule changed');
  });

  test('cancelBooking posts cancellation reason and maps INVALID_BOOKING_STATE', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': true,
        'data': {
          'id': 'b-1',
          'specialistId': 'spec-1',
          'childId': 'child-1',
          'status': 'CANCELLED',
          'scheduledAt': '2026-11-25T10:00:00.000Z',
          'consultationType': 'ONLINE',
          'cancellationReason': 'Schedule changed',
        },
        'message': 'Request completed successfully',
      }, 200);
    });

    final cancelled =
        (await dataSource.cancelBooking(bookingId: 'b-1', reason: 'Schedule changed'))
            .toEntity();
    expect(cancelled.status, BookingStatus.cancelled);
    expect(cancelled.cancellationReason, 'Schedule changed');

    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
      return _jsonResponse({
        'success': false,
        'message': 'Cannot cancel a completed booking',
        'error': {'code': 'INVALID_BOOKING_STATE'},
      }, 409);
    });

    await expectLater(
      () => dataSource.cancelBooking(bookingId: 'b-completed', reason: 'Oops'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('submitReview throws ValidationException gracefully in Hybrid Mode', () async {
    await expectLater(
      () => dataSource.submitReview(
        bookingId: 'b-1',
        specialistId: 'spec-1',
        rating: 5,
        comment: 'Great!',
        authorName: 'Mother',
      ),
      throwsA(isA<ValidationException>()),
    );
  });
}
