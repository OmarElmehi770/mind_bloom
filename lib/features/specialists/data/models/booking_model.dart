import '../../domain/entities/booking.dart';
import 'specialist_model.dart';

class BookingModel {
  const BookingModel({
    required this.id,
    required this.specialistId,
    required this.specialistName,
    required this.specialistTitle,
    required this.specialistAvatarInitials,
    required this.childId,
    required this.childName,
    required this.dateTime,
    required this.format,
    required this.feeEgp,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    this.durationMinutes = 30,
    this.meetingLink,
    this.notes,
    this.proposedNewTime,
    this.cancellationReason,
    this.rejectionReason,
    this.completionNote,
    this.refundAmountEgp,
    this.review,
  });

  factory BookingModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackPaymentMethod,
  }) {
    BookingStatus parseBookingStatus(String? val) {
      switch (val?.trim().toUpperCase()) {
        case 'PENDING':
          return BookingStatus.pending;
        case 'RESCHEDULE_PENDING':
        case 'PENDINGRESCHEDULE':
          return BookingStatus.pendingReschedule;
        case 'COMPLETED':
          return BookingStatus.completed;
        case 'CANCELLED':
          return BookingStatus.cancelled;
        case 'REJECTED':
          return BookingStatus.rejected;
        case 'NO_SHOW':
        case 'NOSHOW':
          return BookingStatus.noShow;
        case 'CONFIRMED':
        default:
          return BookingStatus.confirmed;
      }
    }

    PaymentStatus parsePaymentStatus(String? val, BookingStatus status) {
      if (val != null) {
        switch (val.trim().toLowerCase()) {
          case 'released':
            return PaymentStatus.released;
          case 'refunded':
            return PaymentStatus.refunded;
          case 'escrowheld':
          default:
            return PaymentStatus.escrowHeld;
        }
      }
      if (status == BookingStatus.completed) return PaymentStatus.released;
      if (status == BookingStatus.cancelled || status == BookingStatus.rejected) {
        return PaymentStatus.refunded;
      }
      return PaymentStatus.escrowHeld;
    }

    String parseFormat(Map<String, dynamic> src) {
      final rawType = (src['consultationType'] ?? src['format']) as String?;
      switch (rawType?.trim().toUpperCase()) {
        case 'IN_PERSON':
          return 'in_person';
        case 'ONLINE':
        case 'TELEHEALTH':
        default:
          return 'telehealth';
      }
    }

    final specialistMap = json['specialist'] is Map<String, dynamic>
        ? json['specialist'] as Map<String, dynamic>
        : null;
    final childMap = json['child'] is Map<String, dynamic>
        ? json['child'] as Map<String, dynamic>
        : null;

    final specialistName = (json['specialistName'] as String?) ??
        (specialistMap?['fullName'] as String?) ??
        'Specialist';
    final specialistTitle = (json['specialistTitle'] as String?) ??
        (specialistMap?['specialty'] as String?) ??
        '';
    final specialistInitials = (json['specialistAvatarInitials'] as String?) ??
        SpecialistModel.initialsFromName(specialistName);

    String resolveChildName() {
      final direct = (json['childName'] as String?)?.trim();
      if (direct != null && direct.isNotEmpty) return direct;
      final full = (childMap?['fullName'] as String?)?.trim();
      if (full != null && full.isNotEmpty) return full;
      final first = (childMap?['firstName'] as String?)?.trim() ?? '';
      final last = (childMap?['lastName'] as String?)?.trim() ?? '';
      final combined = '$first $last'.trim();
      return combined.isEmpty ? 'Child' : combined;
    }

    DateTime? resolveProposedNewTime() {
      final direct = json['proposedNewTime'] as String?;
      if (direct != null) return DateTime.parse(direct);

      final proposals = json['proposals'] as List<dynamic>?;
      if (proposals != null && proposals.isNotEmpty) {
        Map<String, dynamic>? picked;
        for (final p in proposals) {
          if (p is Map<String, dynamic> &&
              (p['status'] as String?)?.toUpperCase() == 'PENDING') {
            picked = p;
            break;
          }
        }
        picked ??= proposals.last is Map<String, dynamic>
            ? proposals.last as Map<String, dynamic>
            : null;
        final proposedAt = picked?['proposedAt'] as String?;
        if (proposedAt != null) return DateTime.parse(proposedAt);
      }
      return null;
    }

    final status = parseBookingStatus(json['status'] as String?);
    final rawDateTime = (json['scheduledAt'] ?? json['dateTime']) as String;
    final fee = ((json['priceSnapshot'] ??
                json['feeEgp'] ??
                specialistMap?['consultationFee']) as num?)
            ?.toInt() ??
        0;

    final id = json['id'] as String;
    final format = parseFormat(json);

    String? resolveMeetingLink() {
      final direct = (json['meetingUrl'] ?? json['meetingLink'])?.toString().trim();
      if (direct != null && direct.isNotEmpty) return direct;
      final jitsiRoom = json['jitsiRoom']?.toString().trim();
      if (jitsiRoom != null && jitsiRoom.isNotEmpty) {
        return jitsiRoom.startsWith('http')
            ? jitsiRoom
            : 'https://meet.jit.si/$jitsiRoom';
      }
      if (format == 'telehealth') {
        return Booking.buildJitsiMeetingUrl(id);
      }
      return null;
    }

    return BookingModel(
      id: id,
      specialistId: json['specialistId'] as String,
      specialistName: specialistName,
      specialistTitle: specialistTitle,
      specialistAvatarInitials: specialistInitials,
      childId: json['childId'] as String,
      childName: resolveChildName(),
      dateTime: DateTime.parse(rawDateTime),
      format: format,
      feeEgp: fee,
      paymentMethod:
          (json['paymentMethod'] as String?) ?? fallbackPaymentMethod ?? 'EGP Escrow',
      paymentStatus: parsePaymentStatus(json['paymentStatus'] as String?, status),
      status: status,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 30,
      meetingLink: resolveMeetingLink(),
      notes: (json['reason'] ?? json['notes']) as String?,
      proposedNewTime: resolveProposedNewTime(),
      cancellationReason: json['cancellationReason'] as String?,
      rejectionReason: json['rejectionReason'] as String?,
      completionNote: json['completionNote'] as String?,
      refundAmountEgp: (json['refundAmountEgp'] as num?)?.toInt(),
      review: json['review'] != null
          ? SpecialistReviewModel.fromJson(json['review'] as Map<String, dynamic>)
          : null,
    );
  }

  final String id;
  final String specialistId;
  final String specialistName;
  final String specialistTitle;
  final String specialistAvatarInitials;
  final String childId;
  final String childName;
  final DateTime dateTime;
  final String format;
  final int feeEgp;
  final String paymentMethod;
  final PaymentStatus paymentStatus;
  final BookingStatus status;
  final int durationMinutes;
  final String? meetingLink;
  final String? notes;
  final DateTime? proposedNewTime;
  final String? cancellationReason;
  final String? rejectionReason;
  final String? completionNote;
  final int? refundAmountEgp;
  final SpecialistReviewModel? review;

  static String paymentStatusToString(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.released:
        return 'released';
      case PaymentStatus.refunded:
        return 'refunded';
      case PaymentStatus.escrowHeld:
        return 'escrowHeld';
    }
  }

  static String bookingStatusToString(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.pendingReschedule:
        return 'pendingReschedule';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.cancelled:
        return 'cancelled';
      case BookingStatus.rejected:
        return 'rejected';
      case BookingStatus.noShow:
        return 'noShow';
      case BookingStatus.confirmed:
        return 'confirmed';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'specialistId': specialistId,
        'specialistName': specialistName,
        'specialistTitle': specialistTitle,
        'specialistAvatarInitials': specialistAvatarInitials,
        'childId': childId,
        'childName': childName,
        'dateTime': dateTime.toIso8601String(),
        'format': format,
        'feeEgp': feeEgp,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatusToString(paymentStatus),
        'status': bookingStatusToString(status),
        'durationMinutes': durationMinutes,
        'meetingLink': ?meetingLink,
        'notes': ?notes,
        if (proposedNewTime != null) 'proposedNewTime': proposedNewTime!.toIso8601String(),
        'cancellationReason': ?cancellationReason,
        'rejectionReason': ?rejectionReason,
        'completionNote': ?completionNote,
        'refundAmountEgp': ?refundAmountEgp,
        if (review != null) 'review': review!.toJson(),
      };

  Booking toEntity() => Booking(
        id: id,
        specialistId: specialistId,
        specialistName: specialistName,
        specialistTitle: specialistTitle,
        specialistAvatarInitials: specialistAvatarInitials,
        childId: childId,
        childName: childName,
        dateTime: dateTime,
        format: format,
        feeEgp: feeEgp,
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        status: status,
        durationMinutes: durationMinutes,
        meetingLink: meetingLink,
        notes: notes,
        proposedNewTime: proposedNewTime,
        cancellationReason: cancellationReason,
        rejectionReason: rejectionReason,
        completionNote: completionNote,
        refundAmountEgp: refundAmountEgp,
        review: review?.toEntity(),
      );
}
