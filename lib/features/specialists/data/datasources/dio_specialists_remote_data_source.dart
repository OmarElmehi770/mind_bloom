import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_exception_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/specialists_repository.dart';
import '../models/booking_model.dart';
import '../models/specialist_model.dart';
import 'specialists_remote_data_source.dart';

/// Real REST implementation of [SpecialistsRemoteDataSource] backed by [DioClient].
class DioSpecialistsRemoteDataSource implements SpecialistsRemoteDataSource {
  const DioSpecialistsRemoteDataSource(this._client);

  final DioClient _client;

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<List<SpecialistModel>> getSpecialists({
    String? query,
    String? specialty,
    String? format,
    double? maxFee,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        '/mother/specialists',
        queryParameters: {
          'page': 1,
          'limit': 50,
          if (query != null && query.trim().isNotEmpty) 'search': query.trim(),
          if (specialty != null && specialty.trim().isNotEmpty && specialty != 'All')
            'specialty': specialty.trim(),
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic> || data['items'] is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }

      var models = (data['items'] as List<dynamic>)
          .map((e) => SpecialistModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (format != null && format.trim().isNotEmpty && format != 'all') {
        models = models.where((s) => s.sessionFormats.contains(format)).toList();
      }

      if (maxFee != null && maxFee > 0) {
        models = models.where((s) => s.feeEgp <= maxFee).toList();
      }

      return models;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<List<SpecialistSlotModel>> getSpecialistSlots(
    String specialistId, {
    String? from,
    String? to,
    int durationMinutes = 30,
  }) async {
    try {
      final now = DateTime.now();
      final resolvedFrom = from ?? _dateOnly(now);
      final resolvedTo = to ?? _dateOnly(now.add(const Duration(days: 10)));

      final response = await _client.dio.get<dynamic>(
        '/mother/specialists/$specialistId/slots',
        queryParameters: {
          'from': resolvedFrom,
          'to': resolvedTo,
          'durationMinutes': durationMinutes,
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic> || data['slots'] is! List<dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      final slots = (data['slots'] as List<dynamic>)
          .take(24)
          .map((s) => SpecialistSlotModel.fromJson(s as Map<String, dynamic>))
          .toList();
      return slots;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<SpecialistModel> getSpecialistById(String id) async {
    try {
      final detailFuture = _client.dio.get<dynamic>('/mother/specialists/$id');
      final slotsFuture = getSpecialistSlots(id).catchError((_) => <SpecialistSlotModel>[]);

      final results = await Future.wait<dynamic>([detailFuture, slotsFuture]);
      final response = results[0] as Response<dynamic>;
      final slots = results[1] as List<SpecialistSlotModel>;

      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return SpecialistModel.fromJson(data, slotsOverride: slots);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<List<BookingModel>> getBookings({String? childId}) async {
    try {
      final results = await Future.wait([
        _client.dio.get<dynamic>('/mother/appointments/upcoming'),
        _client.dio.get<dynamic>(
          '/mother/appointments/history',
          queryParameters: const {'page': 1, 'limit': 50},
        ),
      ]);

      final upcomingData = ApiExceptionMapper.unwrapEnvelope(results[0].data);
      final historyData = ApiExceptionMapper.unwrapEnvelope(results[1].data);

      final combined = <BookingModel>[];
      final seenIds = <String>{};

      if (upcomingData is List<dynamic>) {
        for (final item in upcomingData) {
          final model = BookingModel.fromJson(item as Map<String, dynamic>);
          if (seenIds.add(model.id)) combined.add(model);
        }
      }

      if (historyData is Map<String, dynamic> && historyData['items'] is List<dynamic>) {
        for (final item in historyData['items'] as List<dynamic>) {
          final model = BookingModel.fromJson(item as Map<String, dynamic>);
          if (seenIds.add(model.id)) combined.add(model);
        }
      }

      if (childId != null && childId.isNotEmpty) {
        return combined.where((b) => b.childId == childId).toList();
      }
      return combined;
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    try {
      final response = await _client.dio.get<dynamic>('/mother/appointments/$id');
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return BookingModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<BookingModel> createBooking(CreateBookingParams params) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/appointments',
        data: {
          'childId': params.childId,
          'specialistId': params.specialist.id,
          'scheduledAt': params.slot.dateTime.toUtc().toIso8601String(),
          'durationMinutes': params.slot.durationMinutes,
          'consultationType': params.format == 'in_person' ? 'IN_PERSON' : 'ONLINE',
          'reason': 'Mother portal booking for ${params.childName}',
          'meetingUrl': null,
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }

      if (params.consentGranted) {
        try {
          await _client.dio.post<dynamic>(
            '/mother/children/${params.childId}/consents',
            data: {'specialistId': params.specialist.id},
          );
        } catch (_) {
          // Non-fatal: e.g. 409 CONSENT_ALREADY_ACTIVE if consent was already granted.
        }
      }

      return BookingModel.fromJson(data, fallbackPaymentMethod: params.paymentMethod);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<BookingModel> cancelBooking({
    required String bookingId,
    required String reason,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        '/mother/appointments/$bookingId/cancel',
        data: {
          if (reason.trim().isNotEmpty) 'reason': reason.trim(),
        },
      );
      final data = ApiExceptionMapper.unwrapEnvelope(response.data);
      if (data is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response format from server.');
      }
      return BookingModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiExceptionMapper.fromDioException(e);
    }
  }

  @override
  Future<BookingModel> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  }) async {
    // Hybrid Mode: backend does not expose a booking review endpoint yet.
    throw const ValidationException(
      'Submitting specialist reviews is not supported by the server yet.',
    );
  }
}
