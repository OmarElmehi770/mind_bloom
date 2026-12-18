import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../../domain/repositories/specialists_repository.dart';
import '../models/booking_model.dart';
import '../models/specialist_model.dart';

abstract interface class SpecialistsRemoteDataSource {
  Future<List<SpecialistModel>> getSpecialists({
    String? query,
    String? specialty,
    String? format,
    double? maxFee,
  });

  Future<SpecialistModel> getSpecialistById(String id);

  Future<List<SpecialistSlotModel>> getSpecialistSlots(
    String specialistId, {
    String? from,
    String? to,
    int durationMinutes = 30,
  });

  Future<List<BookingModel>> getBookings({String? childId});

  Future<BookingModel> getBookingById(String id);

  Future<BookingModel> createBooking(CreateBookingParams params);

  Future<BookingModel> cancelBooking({
    required String bookingId,
    required String reason,
  });

  Future<BookingModel> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  });
}

class SpecialistsRemoteDataSourceImpl implements SpecialistsRemoteDataSource {
  const SpecialistsRemoteDataSourceImpl(this._db);

  final MockDatabase _db;

  @override
  Future<List<SpecialistModel>> getSpecialists({
    String? query,
    String? specialty,
    String? format,
    double? maxFee,
  }) async {
    final list = _db.all('specialists');
    var models = list.map((json) => SpecialistModel.fromJson(json)).toList();

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      models = models
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.title.toLowerCase().contains(q) ||
              s.specialty.toLowerCase().contains(q) ||
              s.clinicLocation.toLowerCase().contains(q))
          .toList();
    }

    if (specialty != null && specialty.trim().isNotEmpty && specialty != 'All') {
      models = models.where((s) => s.specialty == specialty).toList();
    }

    if (format != null && format.trim().isNotEmpty && format != 'all') {
      models = models.where((s) => s.sessionFormats.contains(format)).toList();
    }

    if (maxFee != null && maxFee > 0) {
      models = models.where((s) => s.feeEgp <= maxFee).toList();
    }

    return models;
  }

  @override
  Future<SpecialistModel> getSpecialistById(String id) async {
    final record = _db.findById('specialists', id);
    if (record == null) {
      throw NotFoundException('Specialist not found: $id');
    }
    return SpecialistModel.fromJson(record);
  }

  @override
  Future<List<SpecialistSlotModel>> getSpecialistSlots(
    String specialistId, {
    String? from,
    String? to,
    int durationMinutes = 30,
  }) async {
    final specialist = await getSpecialistById(specialistId);
    return specialist.availableSlots;
  }

  @override
  Future<List<BookingModel>> getBookings({String? childId}) async {
    var list = _db.all('bookings');
    if (childId != null && childId.isNotEmpty) {
      list = list.where((item) => item['childId'] == childId).toList();
    }
    return list.map((json) => BookingModel.fromJson(json)).toList();
  }

  @override
  Future<BookingModel> getBookingById(String id) async {
    final record = _db.findById('bookings', id);
    if (record == null) {
      throw NotFoundException('Booking not found: $id');
    }
    return BookingModel.fromJson(record);
  }

  @override
  Future<BookingModel> createBooking(CreateBookingParams params) async {
    final bookingId = 'bk_${DateTime.now().millisecondsSinceEpoch}';
    final meetingLink = params.format == 'telehealth'
        ? 'https://meet.jit.si/mindbloom-$bookingId'
        : null;

    final bookingJson = <String, dynamic>{
      'id': bookingId,
      'specialistId': params.specialist.id,
      'specialistName': params.specialist.name,
      'specialistTitle': params.specialist.title,
      'specialistAvatarInitials': params.specialist.avatarInitials,
      'childId': params.childId,
      'childName': params.childName,
      'dateTime': params.slot.dateTime.toIso8601String(),
      'format': params.format,
      'feeEgp': params.specialist.feeEgp,
      'paymentMethod': params.paymentMethod,
      'paymentStatus': 'escrowHeld',
      'status': 'confirmed',
      'meetingLink': ?meetingLink,
      'notes': 'Booked consultation for ${params.childName}.',
    };

    await _db.insert('bookings', bookingJson);

    // Also sync to calendar_events (Blue Specialist Appointment #4C84E8)
    final eventId = 'evt_${DateTime.now().millisecondsSinceEpoch}';
    final eventJson = <String, dynamic>{
      'id': eventId,
      'childId': params.childId,
      'childName': params.childName,
      'type': 'appointment',
      'title': 'Consultation: ${params.specialist.name}',
      'description': 'Consultation session with ${params.specialist.title}.',
      'startTime': params.slot.dateTime.toIso8601String(),
      'endTime': params.slot.dateTime
          .add(const Duration(minutes: 45))
          .toIso8601String(),
      'isCompleted': false,
      'isReschedulePending': false,
      'proposedNewTime': null,
      'specialistName': params.specialist.name,
      'locationOrMode': params.format == 'telehealth'
          ? 'Video Telehealth'
          : 'In-Person • ${params.specialist.clinicLocation}',
    };
    await _db.insert('calendar_events', eventJson);

    // If consent granted, record in consents table
    if (params.consentGranted) {
      final consents = _db.all('consents');
      final existingIndex = consents.indexWhere((c) =>
          c['childId'] == params.childId &&
          c['specialistId'] == params.specialist.id);

      final nowIso = DateTime.now().toIso8601String();
      if (existingIndex >= 0) {
        final existing = consents[existingIndex];
        final auditLog = List<Map<String, dynamic>>.from(
            (existing['auditLog'] as List<dynamic>?) ?? []);
        auditLog.add({
          'id': 'aud_${DateTime.now().millisecondsSinceEpoch}',
          'action': 'GRANTED',
          'timestamp': nowIso,
          'details': 'Clinical record sharing reaffirmed during booking checkout.',
        });
        await _db.update('consents', {
          ...existing,
          'id': existing['id'] as String,
          'isGranted': true,
          'scope': params.consentScope.toList(),
          'grantedAt': nowIso,
          'revokedAt': null,
          'auditLog': auditLog,
        });
      } else {
        final consentId = 'cns_${DateTime.now().millisecondsSinceEpoch}';
        await _db.insert('consents', {
          'id': consentId,
          'childId': params.childId,
          'childName': params.childName,
          'specialistId': params.specialist.id,
          'specialistName': params.specialist.name,
          'specialistTitle': params.specialist.title,
          'specialistAvatarInitials': params.specialist.avatarInitials,
          'isGranted': true,
          'scope': params.consentScope.toList(),
          'grantedAt': nowIso,
          'revokedAt': null,
          'auditLog': [
            {
              'id': 'aud_${DateTime.now().millisecondsSinceEpoch}',
              'action': 'GRANTED',
              'timestamp': nowIso,
              'details': 'Clinical record sharing granted during booking checkout.',
            }
          ],
        });
      }
    }

    return BookingModel.fromJson(bookingJson);
  }

  @override
  Future<BookingModel> cancelBooking({
    required String bookingId,
    required String reason,
  }) async {
    final record = _db.findById('bookings', bookingId);
    if (record == null) {
      throw Exception('Booking not found: $bookingId');
    }

    final booking = BookingModel.fromJson(record);
    final hoursDiff = booking.dateTime.difference(DateTime.now()).inHours;
    // Policy: >=24h notice gives 100% refund, <24h gives 50% refund
    final refundAmount = hoursDiff >= 24 ? booking.feeEgp : (booking.feeEgp * 0.5).round();

    final updated = await _db.update('bookings', {
      ...record,
      'id': bookingId,
      'status': 'cancelled',
      'paymentStatus': 'refunded',
      'cancellationReason': reason,
      'refundAmountEgp': refundAmount,
    });

    if (updated == null) {
      throw Exception('Failed to update booking $bookingId');
    }

    return BookingModel.fromJson(updated);
  }

  @override
  Future<BookingModel> submitReview({
    required String bookingId,
    required String specialistId,
    required double rating,
    required String comment,
    required String authorName,
  }) async {
    final bookingRecord = _db.findById('bookings', bookingId);
    if (bookingRecord == null) {
      throw Exception('Booking not found: $bookingId');
    }

    final reviewJson = {
      'id': 'rev_${DateTime.now().millisecondsSinceEpoch}',
      'authorName': authorName,
      'rating': rating,
      'comment': comment,
      'date': DateTime.now().toIso8601String().substring(0, 10),
    };

    final updatedBooking = await _db.update('bookings', {
      ...bookingRecord,
      'id': bookingId,
      'review': reviewJson,
    });

    if (updatedBooking == null) {
      throw Exception('Failed to update booking $bookingId');
    }

    // Also update specialist rating and reviews list
    final specialistRecord = _db.findById('specialists', specialistId);
    if (specialistRecord != null) {
      final reviews = List<Map<String, dynamic>>.from(
          (specialistRecord['reviews'] as List<dynamic>?) ?? []);
      reviews.add(reviewJson);
      final totalRating = reviews.fold<double>(
          0.0, (sum, r) => sum + ((r['rating'] as num?)?.toDouble() ?? 5.0));
      final avgRating =
          double.parse((totalRating / reviews.length).toStringAsFixed(1));

      await _db.update('specialists', {
        ...specialistRecord,
        'id': specialistId,
        'reviews': reviews,
        'rating': avgRating,
        'reviewCount': reviews.length,
      });
    }

    return BookingModel.fromJson(updatedBooking);
  }
}
