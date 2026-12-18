import 'package:equatable/equatable.dart';

import 'specialist.dart';

enum BookingStatus {
  pending('Pending Approval'),
  confirmed('Confirmed'),
  pendingReschedule('Reschedule Proposed'),
  completed('Completed'),
  cancelled('Cancelled'),
  rejected('Rejected'),
  noShow('No Show');

  const BookingStatus(this.displayName);
  final String displayName;
}

enum PaymentStatus {
  escrowHeld('Held in Escrow'),
  released('Disbursed'),
  refunded('Refunded (Mock)');

  const PaymentStatus(this.displayName);
  final String displayName;
}

class Booking extends Equatable {
  const Booking({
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

  final String id;
  final String specialistId;
  final String specialistName;
  final String specialistTitle;
  final String specialistAvatarInitials;
  final String childId;
  final String childName;
  final DateTime dateTime;
  final String format; // 'telehealth' | 'in_person'
  final int feeEgp;
  final String paymentMethod; // 'Vodafone Cash' | 'InstaPay' | 'Credit Card'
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
  final SpecialistReview? review;

  static String buildJitsiMeetingUrl(String bookingId) =>
      'https://meet.jit.si/mindbloom-$bookingId';

  String get resolvedMeetingUrl {
    final existing = meetingLink?.trim();
    if (existing != null &&
        existing.startsWith('http') &&
        !existing.contains('telehealth.mindbloom.app')) {
      return existing;
    }
    return buildJitsiMeetingUrl(id);
  }

  bool get isTelehealth => format == 'telehealth';
  bool get isPending => status == BookingStatus.pending;
  bool get isUpcoming => status == BookingStatus.confirmed || status == BookingStatus.pending;
  bool get isPendingReschedule => status == BookingStatus.pendingReschedule;
  bool get isCompleted => status == BookingStatus.completed;
  bool get isCancelled => status == BookingStatus.cancelled;
  bool get isRejected => status == BookingStatus.rejected;
  bool get isNoShow => status == BookingStatus.noShow;
  bool get canCancel =>
      status == BookingStatus.pending ||
      status == BookingStatus.confirmed ||
      status == BookingStatus.pendingReschedule;

  Booking copyWith({
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    int? durationMinutes,
    DateTime? proposedNewTime,
    String? cancellationReason,
    String? rejectionReason,
    String? completionNote,
    int? refundAmountEgp,
    SpecialistReview? review,
  }) =>
      Booking(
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
        paymentStatus: paymentStatus ?? this.paymentStatus,
        status: status ?? this.status,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        meetingLink: meetingLink,
        notes: notes,
        proposedNewTime: proposedNewTime ?? this.proposedNewTime,
        cancellationReason: cancellationReason ?? this.cancellationReason,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        completionNote: completionNote ?? this.completionNote,
        refundAmountEgp: refundAmountEgp ?? this.refundAmountEgp,
        review: review ?? this.review,
      );

  @override
  List<Object?> get props => [
        id,
        specialistId,
        specialistName,
        specialistTitle,
        specialistAvatarInitials,
        childId,
        childName,
        dateTime,
        format,
        feeEgp,
        paymentMethod,
        paymentStatus,
        status,
        durationMinutes,
        meetingLink,
        notes,
        proposedNewTime,
        cancellationReason,
        rejectionReason,
        completionNote,
        refundAmountEgp,
        review,
      ];
}
