import 'package:equatable/equatable.dart';

/// Lifecycle status of a specialist-authored clinical treatment plan.
enum TreatmentPlanStatus {
  draft,
  pendingReview,
  modificationRequested,
  approved,
  pendingPayment,
  active,
  completed,
  cancelled,
  declined;

  /// Parses backend string status into [TreatmentPlanStatus].
  static TreatmentPlanStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'DRAFT' => TreatmentPlanStatus.draft,
      'PENDING_MOTHER_APPROVAL' ||
      'PENDING_REVIEW' ||
      'PROPOSED' =>
        TreatmentPlanStatus.pendingReview,
      'MODIFICATION_REQUESTED' => TreatmentPlanStatus.modificationRequested,
      'APPROVED' => TreatmentPlanStatus.approved,
      'PENDING_PAYMENT' => TreatmentPlanStatus.pendingPayment,
      'ACTIVE' => TreatmentPlanStatus.active,
      'COMPLETED' => TreatmentPlanStatus.completed,
      'CANCELLED' => TreatmentPlanStatus.cancelled,
      'DECLINED' => TreatmentPlanStatus.declined,
      _ => TreatmentPlanStatus.draft,
    };
  }

  /// User-facing status badge label.
  String get displayName => switch (this) {
        TreatmentPlanStatus.draft => 'Draft',
        TreatmentPlanStatus.pendingReview => 'Pending Review',
        TreatmentPlanStatus.modificationRequested => 'Modification Requested',
        TreatmentPlanStatus.approved => 'Approved',
        TreatmentPlanStatus.pendingPayment => 'Pending Payment',
        TreatmentPlanStatus.active => 'Active',
        TreatmentPlanStatus.completed => 'Completed',
        TreatmentPlanStatus.cancelled => 'Cancelled',
        TreatmentPlanStatus.declined => 'Declined',
      };

  /// Canonical backend enum string.
  String get apiValue => switch (this) {
        TreatmentPlanStatus.draft => 'DRAFT',
        TreatmentPlanStatus.pendingReview => 'PENDING_MOTHER_APPROVAL',
        TreatmentPlanStatus.modificationRequested => 'MODIFICATION_REQUESTED',
        TreatmentPlanStatus.approved => 'APPROVED',
        TreatmentPlanStatus.pendingPayment => 'PENDING_PAYMENT',
        TreatmentPlanStatus.active => 'ACTIVE',
        TreatmentPlanStatus.completed => 'COMPLETED',
        TreatmentPlanStatus.cancelled => 'CANCELLED',
        TreatmentPlanStatus.declined => 'DECLINED',
      };

  /// Whether the mother can currently approve, request modification, or decline.
  bool get canMotherReview => this == TreatmentPlanStatus.pendingReview;

  /// Whether the plan is waiting on invoice settlement.
  bool get canPay =>
      this == TreatmentPlanStatus.pendingPayment ||
      this == TreatmentPlanStatus.approved;
}

/// Lifecycle status of an individual session inside a [TreatmentPlan].
enum TreatmentSessionStatus {
  scheduled,
  completed,
  cancelled,
  rescheduled,
  noShow;

  static TreatmentSessionStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    return switch (normalized) {
      'SCHEDULED' => TreatmentSessionStatus.scheduled,
      'COMPLETED' => TreatmentSessionStatus.completed,
      'CANCELLED' => TreatmentSessionStatus.cancelled,
      'RESCHEDULED' => TreatmentSessionStatus.rescheduled,
      'NO_SHOW' => TreatmentSessionStatus.noShow,
      _ => TreatmentSessionStatus.scheduled,
    };
  }

  String get displayName => switch (this) {
        TreatmentSessionStatus.scheduled => 'Scheduled',
        TreatmentSessionStatus.completed => 'Completed',
        TreatmentSessionStatus.cancelled => 'Cancelled',
        TreatmentSessionStatus.rescheduled => 'Rescheduled',
        TreatmentSessionStatus.noShow => 'No-Show',
      };
}

class TreatmentPlanSession extends Equatable {
  const TreatmentPlanSession({
    required this.id,
    required this.treatmentPlanId,
    required this.sessionNumber,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.sessionFee,
    required this.currency,
    required this.status,
    this.notes,
    this.completionNote,
    this.completedAt,
    this.bookingId,
    this.bookingStatus,
  });

  final String id;
  final String treatmentPlanId;
  final int sessionNumber;
  final DateTime scheduledAt;
  final int durationMinutes;
  final int sessionFee;
  final String currency;
  final TreatmentSessionStatus status;
  final String? notes;
  final String? completionNote;
  final DateTime? completedAt;
  final String? bookingId;
  final String? bookingStatus;

  @override
  List<Object?> get props => [
        id,
        treatmentPlanId,
        sessionNumber,
        scheduledAt,
        durationMinutes,
        sessionFee,
        currency,
        status,
        notes,
        completionNote,
        completedAt,
        bookingId,
        bookingStatus,
      ];
}

class TreatmentPlanPayment extends Equatable {
  const TreatmentPlanPayment({
    required this.id,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.transactionReference,
    required this.status,
    this.paidAt,
  });

  final String id;
  final int amount;
  final String currency;
  final String paymentMethod;
  final String transactionReference;
  final String status;
  final DateTime? paidAt;

  @override
  List<Object?> get props => [
        id,
        amount,
        currency,
        paymentMethod,
        transactionReference,
        status,
        paidAt,
      ];
}

class TreatmentInvoice extends Equatable {
  const TreatmentInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.treatmentPlanId,
    required this.sessionCount,
    required this.sessionFee,
    required this.subtotal,
    required this.discount,
    required this.totalAmount,
    required this.currency,
    required this.status,
    required this.paymentStatus,
    this.dueDate,
    this.paidAt,
    this.createdAt,
    this.payments = const [],
  });

  final String id;
  final String invoiceNumber;
  final String treatmentPlanId;
  final int sessionCount;
  final int sessionFee;
  final int subtotal;
  final int discount;
  final int totalAmount;
  final String currency;
  final String status;
  final String paymentStatus;
  final DateTime? dueDate;
  final DateTime? paidAt;
  final DateTime? createdAt;
  final List<TreatmentPlanPayment> payments;

  bool get isPaid =>
      paymentStatus.toUpperCase() == 'PAID' || status.toUpperCase() == 'PAID';

  @override
  List<Object?> get props => [
        id,
        invoiceNumber,
        treatmentPlanId,
        sessionCount,
        sessionFee,
        subtotal,
        discount,
        totalAmount,
        currency,
        status,
        paymentStatus,
        dueDate,
        paidAt,
        createdAt,
        payments,
      ];
}

class TreatmentPlanProgress extends Equatable {
  const TreatmentPlanProgress({
    required this.totalSessions,
    required this.completedSessions,
    required this.upcomingSessions,
    required this.cancelledSessions,
    required this.remainingSessions,
    required this.progressPercentage,
  });

  final int totalSessions;
  final int completedSessions;
  final int upcomingSessions;
  final int cancelledSessions;
  final int remainingSessions;
  final int progressPercentage;

  @override
  List<Object?> get props => [
        totalSessions,
        completedSessions,
        upcomingSessions,
        cancelledSessions,
        remainingSessions,
        progressPercentage,
      ];
}

class TreatmentPlanRevision extends Equatable {
  const TreatmentPlanRevision({
    required this.id,
    required this.action,
    this.fromStatus,
    this.toStatus,
    this.actorRole,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String? fromStatus;
  final String? toStatus;
  final String? actorRole;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        action,
        fromStatus,
        toStatus,
        actorRole,
        note,
        createdAt,
      ];
}

class TreatmentPlan extends Equatable {
  const TreatmentPlan({
    required this.id,
    required this.specialistId,
    required this.specialistName,
    required this.specialistSpecialty,
    required this.specialistAvatarInitials,
    required this.childId,
    required this.childName,
    required this.title,
    this.description,
    this.treatmentGoals,
    required this.totalSessions,
    required this.sessionDurationMinutes,
    required this.sessionFee,
    required this.currency,
    required this.subtotal,
    required this.discount,
    required this.totalAmount,
    this.startDate,
    this.endDate,
    required this.status,
    this.motherModificationRequest,
    this.modificationRequestedAt,
    this.approvedAt,
    this.activatedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancellationReason,
    required this.createdAt,
    this.sessions = const [],
    this.invoice,
    this.progress,
    this.revisionHistory = const [],
    this.frequency,
  });

  final String id;
  final String specialistId;
  final String specialistName;
  final String specialistSpecialty;
  final String specialistAvatarInitials;
  final String childId;
  final String childName;
  final String title;
  final String? description;
  final String? treatmentGoals;
  final int totalSessions;
  final int sessionDurationMinutes;
  final int sessionFee;
  final String currency;
  final int subtotal;
  final int discount;
  final int totalAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final TreatmentPlanStatus status;
  final String? motherModificationRequest;
  final DateTime? modificationRequestedAt;
  final DateTime? approvedAt;
  final DateTime? activatedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final DateTime createdAt;
  final List<TreatmentPlanSession> sessions;
  final TreatmentInvoice? invoice;
  final TreatmentPlanProgress? progress;
  final List<TreatmentPlanRevision> revisionHistory;
  final String? frequency;

  /// Human-readable cadence derived from explicit frequency or session spacing.
  String get displayFrequency {
    final explicit = frequency?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    if (sessions.length >= 2) {
      final sorted = [...sessions]
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      final days =
          sorted[1].scheduledAt.difference(sorted[0].scheduledAt).inDays.abs();
      if (days <= 1) return 'Daily';
      if (days <= 4) return 'Twice weekly';
      if (days <= 8) return 'Weekly';
      if (days <= 16) return 'Bi-weekly';
    }
    return '$totalSessions sessions · ${sessionDurationMinutes}m';
  }

  TreatmentPlan copyWith({
    String? id,
    String? specialistId,
    String? specialistName,
    String? specialistSpecialty,
    String? specialistAvatarInitials,
    String? childId,
    String? childName,
    String? title,
    String? description,
    String? treatmentGoals,
    int? totalSessions,
    int? sessionDurationMinutes,
    int? sessionFee,
    String? currency,
    int? subtotal,
    int? discount,
    int? totalAmount,
    DateTime? startDate,
    DateTime? endDate,
    TreatmentPlanStatus? status,
    String? motherModificationRequest,
    DateTime? modificationRequestedAt,
    DateTime? approvedAt,
    DateTime? activatedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
    DateTime? createdAt,
    List<TreatmentPlanSession>? sessions,
    TreatmentInvoice? invoice,
    TreatmentPlanProgress? progress,
    List<TreatmentPlanRevision>? revisionHistory,
    String? frequency,
  }) {
    return TreatmentPlan(
      id: id ?? this.id,
      specialistId: specialistId ?? this.specialistId,
      specialistName: specialistName ?? this.specialistName,
      specialistSpecialty: specialistSpecialty ?? this.specialistSpecialty,
      specialistAvatarInitials:
          specialistAvatarInitials ?? this.specialistAvatarInitials,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      title: title ?? this.title,
      description: description ?? this.description,
      treatmentGoals: treatmentGoals ?? this.treatmentGoals,
      totalSessions: totalSessions ?? this.totalSessions,
      sessionDurationMinutes:
          sessionDurationMinutes ?? this.sessionDurationMinutes,
      sessionFee: sessionFee ?? this.sessionFee,
      currency: currency ?? this.currency,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      totalAmount: totalAmount ?? this.totalAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      motherModificationRequest:
          motherModificationRequest ?? this.motherModificationRequest,
      modificationRequestedAt:
          modificationRequestedAt ?? this.modificationRequestedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      activatedAt: activatedAt ?? this.activatedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt ?? this.createdAt,
      sessions: sessions ?? this.sessions,
      invoice: invoice ?? this.invoice,
      progress: progress ?? this.progress,
      revisionHistory: revisionHistory ?? this.revisionHistory,
      frequency: frequency ?? this.frequency,
    );
  }

  @override
  List<Object?> get props => [
        id,
        specialistId,
        specialistName,
        specialistSpecialty,
        specialistAvatarInitials,
        childId,
        childName,
        title,
        description,
        treatmentGoals,
        totalSessions,
        sessionDurationMinutes,
        sessionFee,
        currency,
        subtotal,
        discount,
        totalAmount,
        startDate,
        endDate,
        status,
        motherModificationRequest,
        modificationRequestedAt,
        approvedAt,
        activatedAt,
        completedAt,
        cancelledAt,
        cancellationReason,
        createdAt,
        sessions,
        invoice,
        progress,
        revisionHistory,
        frequency,
      ];
}
