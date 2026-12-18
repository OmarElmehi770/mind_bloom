import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mommies_groub/core/result/result.dart';
import 'package:mommies_groub/features/specialists/domain/entities/booking.dart';
import 'package:mommies_groub/features/specialists/domain/entities/specialist.dart';
import 'package:mommies_groub/features/specialists/domain/repositories/specialists_repository.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/my_bookings_cubit.dart';
import 'package:mommies_groub/features/specialists/presentation/cubit/my_bookings_state.dart';

class MockSpecialistsRepository extends Mock implements SpecialistsRepository {}

void main() {
  late MockSpecialistsRepository mockRepository;
  late MyBookingsCubit cubit;

  final sampleBooking = Booking(
    id: 'bk_1',
    specialistId: 'spec_1',
    specialistName: 'Dr. Mona El-Sayed',
    specialistTitle: 'Senior Speech-Language Pathologist',
    specialistAvatarInitials: 'ME',
    childId: 'c_adam',
    childName: 'Adam',
    dateTime: DateTime.now().add(const Duration(days: 3)),
    format: 'telehealth',
    feeEgp: 650,
    paymentMethod: 'Vodafone Cash',
    paymentStatus: PaymentStatus.escrowHeld,
    status: BookingStatus.confirmed,
  );

  setUp(() {
    mockRepository = MockSpecialistsRepository();
    cubit = MyBookingsCubit(mockRepository);
  });

  tearDown(() => cubit.close());

  group('MyBookingsCubit', () {
    test('loadBookings emits success with bookings list', () async {
      when(() => mockRepository.getBookings(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleBooking]));

      await cubit.loadBookings();

      expect(cubit.state.status, MyBookingsStatus.success);
      expect(cubit.state.bookings.length, 1);
      expect(cubit.state.upcomingBookings.length, 1);
      expect(cubit.state.completedBookings, isEmpty);
    });

    test('cancelBooking updates the booking status in state', () async {
      final cancelledBooking = sampleBooking.copyWith(
        status: BookingStatus.cancelled,
        paymentStatus: PaymentStatus.refunded,
        cancellationReason: 'Mother schedule conflict',
      );

      when(() => mockRepository.getBookings(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleBooking]));
      when(() => mockRepository.cancelBooking(
            bookingId: 'bk_1',
            reason: 'Mother schedule conflict',
          )).thenAnswer((_) async => Ok(cancelledBooking));

      await cubit.loadBookings();
      final result = await cubit.cancelBooking(
        bookingId: 'bk_1',
        reason: 'Mother schedule conflict',
      );

      expect(result, isTrue);
      expect(cubit.state.bookings.first.status, BookingStatus.cancelled);
      expect(cubit.state.cancelledBookings.length, 1);
      expect(cubit.state.upcomingBookings, isEmpty);
    });

    test('submitReview attaches review and updates state', () async {
      final reviewedBooking = sampleBooking.copyWith(
        status: BookingStatus.completed,
        review: const SpecialistReview(
          id: 'rev_1',
          authorName: 'Sara Ahmed',
          rating: 5.0,
          comment: 'Outstanding support for Adam!',
          date: '2026-11-21',
        ),
      );

      when(() => mockRepository.getBookings(childId: any(named: 'childId')))
          .thenAnswer((_) async => Ok([sampleBooking]));
      when(() => mockRepository.submitReview(
            bookingId: 'bk_1',
            specialistId: 'spec_1',
            rating: 5.0,
            comment: 'Outstanding support for Adam!',
            authorName: 'Sara Ahmed',
          )).thenAnswer((_) async => Ok(reviewedBooking));

      await cubit.loadBookings();
      final result = await cubit.submitReview(
        bookingId: 'bk_1',
        specialistId: 'spec_1',
        rating: 5.0,
        comment: 'Outstanding support for Adam!',
        authorName: 'Sara Ahmed',
      );

      expect(result, isTrue);
      expect(cubit.state.bookings.first.review?.rating, 5.0);
    });
  });
}
