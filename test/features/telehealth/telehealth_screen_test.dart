import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/consent/domain/entities/consent_record.dart';
import 'package:mommies_groub/features/consent/domain/repositories/consent_repository.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/specialists/domain/repositories/specialists_repository.dart';
import 'package:mommies_groub/features/telehealth/presentation/pages/telehealth_screen.dart';

class MockSpecialistsRepository extends Mock implements SpecialistsRepository {}

class MockConsentRepository extends Mock implements ConsentRepository {}

void main() {
  late MockSpecialistsRepository mockSpecRepo;
  late MockConsentRepository mockConsentRepo;

  final sampleBooking = Booking(
    id: 'bk_1',
    specialistId: 'spec_1',
    specialistName: 'Dr. Mona El-Sayed',
    specialistTitle: 'Senior Speech-Language Pathologist',
    specialistAvatarInitials: 'ME',
    childId: 'c_adam',
    childName: 'Adam',
    dateTime: DateTime.now(),
    format: 'telehealth',
    feeEgp: 650,
    paymentMethod: 'Vodafone Cash',
    paymentStatus: PaymentStatus.escrowHeld,
    status: BookingStatus.confirmed,
  );

  final sampleRevokedConsent = ConsentRecord(
    id: 'cns_1',
    childId: 'c_adam',
    childName: 'Adam',
    specialistId: 'spec_1',
    specialistName: 'Dr. Mona El-Sayed',
    specialistTitle: 'Senior Speech-Language Pathologist',
    specialistAvatarInitials: 'ME',
    isGranted: false,
    scope: const ['milestones'],
    grantedAt: DateTime.parse('2026-11-20 10:00:00'),
    revokedAt: DateTime.now(),
  );

  setUp(() {
    mockSpecRepo = MockSpecialistsRepository();
    mockConsentRepo = MockConsentRepository();

    final sl = GetIt.instance;
    if (sl.isRegistered<SpecialistsRepository>()) {
      sl.unregister<SpecialistsRepository>();
    }
    if (sl.isRegistered<ConsentRepository>()) {
      sl.unregister<ConsentRepository>();
    }

    sl.registerSingleton<SpecialistsRepository>(mockSpecRepo);
    sl.registerSingleton<ConsentRepository>(mockConsentRepo);

    when(() => mockSpecRepo.getBookingById('bk_1'))
        .thenAnswer((_) async => Ok(sampleBooking));
    when(() => mockConsentRepo.revokeConsent(
          consentId: any(named: 'consentId'),
          reason: any(named: 'reason'),
        )).thenAnswer((_) async => Ok(sampleRevokedConsent));
  });

  tearDown(() {
    final sl = GetIt.instance;
    if (sl.isRegistered<SpecialistsRepository>()) {
      sl.unregister<SpecialistsRepository>();
    }
    if (sl.isRegistered<ConsentRepository>()) {
      sl.unregister<ConsentRepository>();
    }
  });

  Widget buildSubject() {
    return const MaterialApp(
      home: TelehealthScreen(bookingId: 'bk_1'),
    );
  }

  group('TelehealthScreen', () {
    testWidgets('renders specialist stream, timer, and encryption badge',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.text('Dr. Mona El-Sayed'), findsWidgets);
      expect(find.text('Senior Speech-Language Pathologist'), findsOneWidget);
      expect(find.text('End-to-End Encrypted'), findsOneWidget);
      expect(find.text('Audio HD • Video Live'), findsOneWidget);
    });

    testWidgets(
        'FR-09: tapping mid-call revoke shows dialog and engages safety lock without ending call',
        (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final revokeBtn =
          find.text('Revoke Record Access Mid-Call (FR-09)');
      expect(revokeBtn, findsOneWidget);

      await tester.tap(revokeBtn);
      await tester.pumpAndSettle();

      // Dialog confirms FR-09 Clinical Safety Exception
      expect(find.text('Revoke Record Access Mid-Call?'), findsOneWidget);
      expect(find.text('Under FR-09 Clinical Safety Exception:'), findsOneWidget);

      final confirmBtn = find.text('Revoke Records Access');
      expect(confirmBtn, findsOneWidget);

      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Lock banner is displayed; video stream remains active
      expect(
        find.text(
            'FR-09 Safety Mode: Records Locked. Live video consultation preserved.'),
        findsOneWidget,
      );
      expect(find.text('Dr. Mona El-Sayed'), findsWidgets);
    });

    testWidgets('mic toggle changes mute state', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.mic_rounded), findsWidgets);

      await tester.tap(find.byTooltip('Mute'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.mic_off_rounded), findsWidgets);
    });
  });
}
