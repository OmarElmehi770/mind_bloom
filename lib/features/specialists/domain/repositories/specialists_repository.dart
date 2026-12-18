import '../../../../core/result/result.dart';
import '../entities/booking.dart';
import '../entities/specialist.dart';

class CreateBookingParams {
  const CreateBookingParams({
    required this.specialist,
    required this.childId,
    required this.childName,
    required this.slot,
    required this.format,
    required this.paymentMethod,
    required this.consentGranted,
    required this.consentScope,
  });

  final Specialist specialist;
  final String childId;
  final String childName;
  final SpecialistSlot slot;
  final String format;
  final String paymentMethod;
  final bool consentGranted;
  final Set<String> consentScope;
}

abstract interface class SpecialistsRepository {
  Future<Result<List<Specialist>>> getSpecialists({
    String? query,
    String? specialty,
    String? format,
    double? maxFee,
  });

  Future<Result<Specialist>> getSpecialistById(String id);

  Future<Result<List<Booking>>> getBookings({String? childId});

  Future<Result<Booking>> getBookingById(String id);

  Future<Result<Booking>> createBooking(CreateBookingParams params);

  Future<Result<Booking>> cancelBooking({
    required String bookingId,
    required String reason,
  });

  Future<Result<Booking>> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  });
}
