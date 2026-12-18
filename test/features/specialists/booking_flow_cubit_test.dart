import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/specialists/domain/entities/specialist.dart';
import 'package:mommies_groub/features/specialists/domain/repositories/specialists_repository.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/booking_flow_cubit.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/booking_flow_state.dart';

class MockSpecialistsRepository extends Mock implements SpecialistsRepository {}

class FakeCreateBookingParams extends Fake implements CreateBookingParams {}

void main() {
  late MockSpecialistsRepository mockRepository;
  late BookingFlowCubit cubit;

  final sampleSpecialist = Specialist(
    id: 'spec_1',
    name: 'Dr. Mona El-Sayed',
    title: 'Senior Speech-Language Pathologist',
    specialty: 'Speech & Language',
    bio: 'Experienced pediatric speech pathologist.',
    avatarInitials: 'ME',
    yearsExperience: 14,
    rating: 4.9,
    reviewCount: 38,
    isVerified: true,
    languages: const ['Arabic', 'English'],
    sessionFormats: const ['telehealth', 'in_person'],
    clinicLocation: 'New Cairo, Egypt',
    feeEgp: 650,
    nextAvailable: 'Today',
    availableSlots: [
      SpecialistSlot(
        id: 'slot_1',
        dateTime: DateTime.parse('2026-11-23 10:00:00'),
        format: 'telehealth',
      ),
    ],
    reviews: const [],
  );

  final sampleBooking = Booking(
    id: 'bk_new',
    specialistId: 'spec_1',
    specialistName: 'Dr. Mona El-Sayed',
    specialistTitle: 'Senior Speech-Language Pathologist',
    specialistAvatarInitials: 'ME',
    childId: 'c_adam',
    childName: 'Adam',
    dateTime: DateTime.parse('2026-11-23 10:00:00'),
    format: 'telehealth',
    feeEgp: 650,
    paymentMethod: 'Vodafone Cash',
    paymentStatus: PaymentStatus.escrowHeld,
    status: BookingStatus.confirmed,
  );

  setUpAll(() {
    registerFallbackValue(FakeCreateBookingParams());
  });

  setUp(() {
    mockRepository = MockSpecialistsRepository();
    cubit = BookingFlowCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('BookingFlowCubit', () {
    test('init populates initial flow state', () {
      cubit.init(
        sampleSpecialist,
        childId: 'c_adam',
        childName: 'Adam',
      );

      expect(cubit.state.specialist, sampleSpecialist);
      expect(cubit.state.childId, 'c_adam');
      expect(cubit.state.childName, 'Adam');
      expect(cubit.state.slot, sampleSpecialist.availableSlots.first);
      expect(cubit.state.format, 'telehealth');
      expect(cubit.state.consentGranted, isTrue);
    });

    test('selectFormat and selectSlot update state correctly', () {
      cubit.init(sampleSpecialist);
      cubit.selectFormat('in_person');
      expect(cubit.state.format, 'in_person');

      final newSlot = SpecialistSlot(
        id: 'slot_2',
        dateTime: DateTime.parse('2026-11-24 14:00:00'),
        format: 'in_person',
      );
      cubit.selectSlot(newSlot);
      expect(cubit.state.slot, newSlot);
    });

    test('consent toggles and scope updates properly', () {
      cubit.init(sampleSpecialist);

      cubit.setConsentGranted(false);
      expect(cubit.state.consentGranted, isFalse);

      cubit.toggleConsentScopeItem('milestones');
      expect(cubit.state.consentScope.contains('milestones'), isFalse);

      cubit.toggleConsentScopeItem('milestones');
      expect(cubit.state.consentScope.contains('milestones'), isTrue);
    });

    test('confirmBooking succeeds and emits created booking', () async {
      when(() => mockRepository.createBooking(any()))
          .thenAnswer((_) async => Ok(sampleBooking));

      cubit.init(
        sampleSpecialist,
        childId: 'c_adam',
        childName: 'Adam',
      );

      final success = await cubit.confirmBooking();

      expect(success, isTrue);
      expect(cubit.state.status, BookingFlowStatus.success);
      expect(cubit.state.createdBooking, sampleBooking);
    });
  });
}
