import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mommies_groub/features/specialists/data/models/booking_model.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/telehealth/utils/telehealth_launcher.dart';

void main() {
  test('Booking.resolvedMeetingUrl builds Jitsi URL from booking id when null', () {
    const json = {
      'id': 'cmwsbmnh2000mmy0pl1ssg5z8',
      'specialistId': 'spec-1',
      'childId': 'child-5',
      'status': 'CONFIRMED',
      'scheduledAt': '2026-11-22T21:06:00.000Z',
      'consultationType': 'ONLINE',
      'priceSnapshot': 330,
      'meetingUrl': null,
    };

    final booking = BookingModel.fromJson(json).toEntity();

    expect(
      booking.meetingLink,
      'https://meet.jit.si/mindbloom-cmwsbmnh2000mmy0pl1ssg5z8',
    );
    expect(
      booking.resolvedMeetingUrl,
      'https://meet.jit.si/mindbloom-cmwsbmnh2000mmy0pl1ssg5z8',
    );
  });

  test('Booking.resolvedMeetingUrl falls back cleanly even when constructed manually', () {
    final booking = Booking(
      id: 'cmwsbmnh2000mmy0pl1ssg5z8',
      specialistId: 'spec-1',
      specialistName: 'Dr. Ahmed Fathy',
      specialistTitle: 'Pediatric Psychology',
      specialistAvatarInitials: 'AF',
      childId: 'child-5',
      childName: 'Zain Bennett',
      dateTime: DateTime.utc(2026, 11, 22, 21, 6),
      format: 'telehealth',
      feeEgp: 330,
      paymentMethod: 'EGP Escrow',
      paymentStatus: PaymentStatus.escrowHeld,
      status: BookingStatus.confirmed,
      meetingLink: null,
    );

    expect(
      booking.resolvedMeetingUrl,
      'https://meet.jit.si/mindbloom-cmwsbmnh2000mmy0pl1ssg5z8',
    );
  });

  testWidgets('TelehealthLauncher launches exact Jitsi Uri and handles failures',
      (tester) async {
    Uri? launchedUri;
    var shouldSucceed = true;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                TelehealthLauncher.launchMeetingUrl(
                  context,
                  url: Booking.buildJitsiMeetingUrl('cmwsbmnh2000mmy0pl1ssg5z8'),
                  launcher: (uri) async {
                    launchedUri = uri;
                    return shouldSucceed;
                  },
                );
              },
              child: const Text('Join Telehealth'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Join Telehealth'));
    await tester.pump();

    expect(
      launchedUri.toString(),
      'https://meet.jit.si/mindbloom-cmwsbmnh2000mmy0pl1ssg5z8',
    );

    shouldSucceed = false;
    await tester.tap(find.text('Join Telehealth'));
    await tester.pump();

    expect(
      find.text(
        'Could not open meeting link: https://meet.jit.si/mindbloom-cmwsbmnh2000mmy0pl1ssg5z8',
      ),
      findsOneWidget,
    );
  });
}
