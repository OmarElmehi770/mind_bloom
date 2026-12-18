import '../../../../core/result/result.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/specialist.dart';
import '../../domain/repositories/specialists_repository.dart';
import '../datasources/specialists_remote_data_source.dart';

class SpecialistsRepositoryImpl implements SpecialistsRepository {
  const SpecialistsRepositoryImpl(this._remoteDataSource);

  final SpecialistsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<Specialist>>> getSpecialists({
    String? query,
    String? specialty,
    String? format,
    double? maxFee,
  }) =>
      guard(() async {
        final models = await _remoteDataSource.getSpecialists(
          query: query,
          specialty: specialty,
          format: format,
          maxFee: maxFee,
        );
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<Specialist>> getSpecialistById(String id) => guard(() async {
        final model = await _remoteDataSource.getSpecialistById(id);
        return model.toEntity();
      });

  @override
  Future<Result<List<Booking>>> getBookings({String? childId}) => guard(() async {
        final models = await _remoteDataSource.getBookings(childId: childId);
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<Booking>> getBookingById(String id) => guard(() async {
        final model = await _remoteDataSource.getBookingById(id);
        return model.toEntity();
      });

  @override
  Future<Result<Booking>> createBooking(CreateBookingParams params) => guard(() async {
        final model = await _remoteDataSource.createBooking(params);
        return model.toEntity();
      });

  @override
  Future<Result<Booking>> cancelBooking({
    required String bookingId,
    required String reason,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.cancelBooking(
          bookingId: bookingId,
          reason: reason,
        );
        return model.toEntity();
      });

  @override
  Future<Result<Booking>> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.submitReview(
          bookingId: bookingId,
          specialistId: specialistId,
          rating: rating,
          comment: comment,
          authorName: authorName,
        );
        return model.toEntity();
      });
}
