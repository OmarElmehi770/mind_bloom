import '../../../specialists/data/models/specialist_model.dart';
import '../../domain/entities/treatment_plan.dart';

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.round();
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null) return parsed.round();
  }
  return fallback;
}

DateTime? _parseDate(dynamic value) {
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}

class TreatmentPlanSessionModel {
  const TreatmentPlanSessionModel({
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

  factory TreatmentPlanSessionModel.fromJson(Map<String, dynamic> json) {
    final booking = json['booking'] is Map<String, dynamic>
        ? json['booking'] as Map<String, dynamic>
        : null;
    return TreatmentPlanSessionModel(
      id: (json['id'] as String?) ?? '',
      treatmentPlanId: (json['treatmentPlanId'] as String?) ?? '',
      sessionNumber: _asInt(json['sessionNumber'], 1),
      scheduledAt:
          _parseDate(json['scheduledAt']) ?? DateTime.now().toUtc(),
      durationMinutes: _asInt(json['durationMinutes'], 30),
      sessionFee: _asInt(json['sessionFee']),
      currency: (json['currency'] as String?) ?? 'EGP',
      status: TreatmentSessionStatus.fromApi(json['status'] as String?),
      notes: json['notes'] as String?,
      completionNote: json['completionNote'] as String?,
      completedAt: _parseDate(json['completedAt']),
      bookingId: booking?['id'] as String?,
      bookingStatus: booking?['status'] as String?,
    );
  }

  factory TreatmentPlanSessionModel.fromEntity(TreatmentPlanSession e) =>
      TreatmentPlanSessionModel(
        id: e.id,
        treatmentPlanId: e.treatmentPlanId,
        sessionNumber: e.sessionNumber,
        scheduledAt: e.scheduledAt,
        durationMinutes: e.durationMinutes,
        sessionFee: e.sessionFee,
        currency: e.currency,
        status: e.status,
        notes: e.notes,
        completionNote: e.completionNote,
        completedAt: e.completedAt,
        bookingId: e.bookingId,
        bookingStatus: e.bookingStatus,
      );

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

  TreatmentPlanSession toEntity() => TreatmentPlanSession(
        id: id,
        treatmentPlanId: treatmentPlanId,
        sessionNumber: sessionNumber,
        scheduledAt: scheduledAt,
        durationMinutes: durationMinutes,
        sessionFee: sessionFee,
        currency: currency,
        status: status,
        notes: notes,
        completionNote: completionNote,
        completedAt: completedAt,
        bookingId: bookingId,
        bookingStatus: bookingStatus,
      );
}

class TreatmentPlanPaymentModel {
  const TreatmentPlanPaymentModel({
    required this.id,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.transactionReference,
    required this.status,
    this.paidAt,
  });

  factory TreatmentPlanPaymentModel.fromJson(Map<String, dynamic> json) =>
      TreatmentPlanPaymentModel(
        id: (json['id'] as String?) ?? '',
        amount: _asInt(json['amount']),
        currency: (json['currency'] as String?) ?? 'EGP',
        paymentMethod: (json['paymentMethod'] as String?) ?? 'MOCK_GATEWAY',
        transactionReference: (json['transactionReference'] as String?) ?? '',
        status: (json['status'] as String?) ?? 'PAID',
        paidAt: _parseDate(json['paidAt'] ?? json['createdAt']),
      );

  factory TreatmentPlanPaymentModel.fromEntity(TreatmentPlanPayment e) =>
      TreatmentPlanPaymentModel(
        id: e.id,
        amount: e.amount,
        currency: e.currency,
        paymentMethod: e.paymentMethod,
        transactionReference: e.transactionReference,
        status: e.status,
        paidAt: e.paidAt,
      );

  final String id;
  final int amount;
  final String currency;
  final String paymentMethod;
  final String transactionReference;
  final String status;
  final DateTime? paidAt;

  TreatmentPlanPayment toEntity() => TreatmentPlanPayment(
        id: id,
        amount: amount,
        currency: currency,
        paymentMethod: paymentMethod,
        transactionReference: transactionReference,
        status: status,
        paidAt: paidAt,
      );
}

class TreatmentInvoiceModel {
  const TreatmentInvoiceModel({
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

  factory TreatmentInvoiceModel.fromJson(Map<String, dynamic> json) {
    final rawPayments = json['payments'] as List<dynamic>? ?? const [];
    return TreatmentInvoiceModel(
      id: (json['id'] as String?) ?? '',
      invoiceNumber: (json['invoiceNumber'] as String?) ?? 'INV-PENDING',
      treatmentPlanId: (json['treatmentPlanId'] as String?) ?? '',
      sessionCount: _asInt(json['sessionCount']),
      sessionFee: _asInt(json['sessionFee']),
      subtotal: _asInt(json['subtotal']),
      discount: _asInt(json['discount']),
      totalAmount: _asInt(json['totalAmount']),
      currency: (json['currency'] as String?) ?? 'EGP',
      status: (json['status'] as String?) ?? 'ISSUED',
      paymentStatus: (json['paymentStatus'] as String?) ?? 'UNPAID',
      dueDate: _parseDate(json['dueDate']),
      paidAt: _parseDate(json['paidAt']),
      createdAt: _parseDate(json['createdAt']),
      payments: rawPayments
          .whereType<Map<String, dynamic>>()
          .map(TreatmentPlanPaymentModel.fromJson)
          .toList(),
    );
  }

  factory TreatmentInvoiceModel.fromEntity(TreatmentInvoice e) =>
      TreatmentInvoiceModel(
        id: e.id,
        invoiceNumber: e.invoiceNumber,
        treatmentPlanId: e.treatmentPlanId,
        sessionCount: e.sessionCount,
        sessionFee: e.sessionFee,
        subtotal: e.subtotal,
        discount: e.discount,
        totalAmount: e.totalAmount,
        currency: e.currency,
        status: e.status,
        paymentStatus: e.paymentStatus,
        dueDate: e.dueDate,
        paidAt: e.paidAt,
        createdAt: e.createdAt,
        payments:
            e.payments.map(TreatmentPlanPaymentModel.fromEntity).toList(),
      );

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
  final List<TreatmentPlanPaymentModel> payments;

  TreatmentInvoice toEntity() => TreatmentInvoice(
        id: id,
        invoiceNumber: invoiceNumber,
        treatmentPlanId: treatmentPlanId,
        sessionCount: sessionCount,
        sessionFee: sessionFee,
        subtotal: subtotal,
        discount: discount,
        totalAmount: totalAmount,
        currency: currency,
        status: status,
        paymentStatus: paymentStatus,
        dueDate: dueDate,
        paidAt: paidAt,
        createdAt: createdAt,
        payments: payments.map((p) => p.toEntity()).toList(),
      );
}

class TreatmentPlanProgressModel {
  const TreatmentPlanProgressModel({
    required this.totalSessions,
    required this.completedSessions,
    required this.upcomingSessions,
    required this.cancelledSessions,
    required this.remainingSessions,
    required this.progressPercentage,
  });

  factory TreatmentPlanProgressModel.fromJson(Map<String, dynamic> json) =>
      TreatmentPlanProgressModel(
        totalSessions: _asInt(json['totalSessions']),
        completedSessions: _asInt(json['completedSessions']),
        upcomingSessions: _asInt(json['upcomingSessions']),
        cancelledSessions: _asInt(json['cancelledSessions']),
        remainingSessions: _asInt(json['remainingSessions']),
        progressPercentage: _asInt(json['progressPercentage']),
      );

  factory TreatmentPlanProgressModel.fromEntity(TreatmentPlanProgress e) =>
      TreatmentPlanProgressModel(
        totalSessions: e.totalSessions,
        completedSessions: e.completedSessions,
        upcomingSessions: e.upcomingSessions,
        cancelledSessions: e.cancelledSessions,
        remainingSessions: e.remainingSessions,
        progressPercentage: e.progressPercentage,
      );

  final int totalSessions;
  final int completedSessions;
  final int upcomingSessions;
  final int cancelledSessions;
  final int remainingSessions;
  final int progressPercentage;

  TreatmentPlanProgress toEntity() => TreatmentPlanProgress(
        totalSessions: totalSessions,
        completedSessions: completedSessions,
        upcomingSessions: upcomingSessions,
        cancelledSessions: cancelledSessions,
        remainingSessions: remainingSessions,
        progressPercentage: progressPercentage,
      );
}

class TreatmentPlanRevisionModel {
  const TreatmentPlanRevisionModel({
    required this.id,
    required this.action,
    this.fromStatus,
    this.toStatus,
    this.actorRole,
    this.note,
    required this.createdAt,
  });

  factory TreatmentPlanRevisionModel.fromJson(Map<String, dynamic> json) =>
      TreatmentPlanRevisionModel(
        id: (json['id'] as String?) ?? '',
        action: (json['action'] as String?) ?? 'UPDATED',
        fromStatus: json['fromStatus'] as String?,
        toStatus: json['toStatus'] as String?,
        actorRole: json['actorRole'] as String?,
        note: json['note'] as String?,
        createdAt: _parseDate(json['createdAt']) ?? DateTime.now().toUtc(),
      );

  factory TreatmentPlanRevisionModel.fromEntity(TreatmentPlanRevision e) =>
      TreatmentPlanRevisionModel(
        id: e.id,
        action: e.action,
        fromStatus: e.fromStatus,
        toStatus: e.toStatus,
        actorRole: e.actorRole,
        note: e.note,
        createdAt: e.createdAt,
      );

  final String id;
  final String action;
  final String? fromStatus;
  final String? toStatus;
  final String? actorRole;
  final String? note;
  final DateTime createdAt;

  TreatmentPlanRevision toEntity() => TreatmentPlanRevision(
        id: id,
        action: action,
        fromStatus: fromStatus,
        toStatus: toStatus,
        actorRole: actorRole,
        note: note,
        createdAt: createdAt,
      );
}

class TreatmentPlanModel {
  const TreatmentPlanModel({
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

  factory TreatmentPlanModel.fromJson(Map<String, dynamic> json) {
    final specialistMap = json['specialist'] is Map<String, dynamic>
        ? json['specialist'] as Map<String, dynamic>
        : null;
    final childMap = json['child'] is Map<String, dynamic>
        ? json['child'] as Map<String, dynamic>
        : null;

    final specialistName = (json['specialistName'] as String?) ??
        (specialistMap?['fullName'] as String?) ??
        'Specialist';
    final specialistSpecialty = (json['specialistSpecialty'] as String?) ??
        (specialistMap?['specialty'] as String?) ??
        'Pediatric Specialist';
    final specialistAvatarInitials =
        (json['specialistAvatarInitials'] as String?) ??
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

    final rawSessions = json['sessions'] as List<dynamic>? ?? const [];
    final sessions = rawSessions
        .whereType<Map<String, dynamic>>()
        .map(TreatmentPlanSessionModel.fromJson)
        .toList();

    TreatmentInvoiceModel? resolveInvoice() {
      if (json['invoice'] is Map<String, dynamic>) {
        return TreatmentInvoiceModel.fromJson(
          json['invoice'] as Map<String, dynamic>,
        );
      }
      final rawInvoices = json['invoices'];
      if (rawInvoices is List<dynamic> && rawInvoices.isNotEmpty) {
        final last = rawInvoices.last;
        if (last is Map<String, dynamic>) {
          return TreatmentInvoiceModel.fromJson(last);
        }
      }
      return null;
    }

    final progressMap = json['progress'] is Map<String, dynamic>
        ? json['progress'] as Map<String, dynamic>
        : null;

    final rawRevisions =
        json['revisionHistory'] as List<dynamic>? ?? const [];

    return TreatmentPlanModel(
      id: (json['id'] as String?) ?? '',
      specialistId:
          (json['specialistId'] as String?) ?? (specialistMap?['id'] as String?) ?? '',
      specialistName: specialistName,
      specialistSpecialty: specialistSpecialty,
      specialistAvatarInitials: specialistAvatarInitials,
      childId:
          (json['childId'] as String?) ?? (childMap?['id'] as String?) ?? '',
      childName: resolveChildName(),
      title: (json['title'] as String?) ?? 'Treatment Plan',
      description: json['description'] as String?,
      treatmentGoals: json['treatmentGoals'] as String?,
      totalSessions: _asInt(json['totalSessions'], sessions.length),
      sessionDurationMinutes: _asInt(json['sessionDurationMinutes'], 30),
      sessionFee: _asInt(json['sessionFee']),
      currency: (json['currency'] as String?) ?? 'EGP',
      subtotal: _asInt(json['subtotal']),
      discount: _asInt(json['discount']),
      totalAmount: _asInt(json['totalAmount']),
      startDate: _parseDate(json['startDate']),
      endDate: _parseDate(json['endDate']),
      status: TreatmentPlanStatus.fromApi(json['status'] as String?),
      motherModificationRequest: json['motherModificationRequest'] as String?,
      modificationRequestedAt: _parseDate(json['modificationRequestedAt']),
      approvedAt: _parseDate(json['approvedAt']),
      activatedAt: _parseDate(json['activatedAt']),
      completedAt: _parseDate(json['completedAt']),
      cancelledAt: _parseDate(json['cancelledAt']),
      cancellationReason: json['cancellationReason'] as String?,
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now().toUtc(),
      sessions: sessions,
      invoice: resolveInvoice(),
      progress: progressMap == null
          ? null
          : TreatmentPlanProgressModel.fromJson(progressMap),
      revisionHistory: rawRevisions
          .whereType<Map<String, dynamic>>()
          .map(TreatmentPlanRevisionModel.fromJson)
          .toList(),
      frequency: json['frequency'] as String?,
    );
  }

  /// Parses `POST /mother/treatment-plans/:id/pay` supporting both nested
  /// `{ plan: {...}, payment: {...}, invoice?: {...} }` and flat plan responses.
  factory TreatmentPlanModel.fromPayResponse(Map<String, dynamic> data) {
    final planMap = data['plan'] is Map<String, dynamic>
        ? data['plan'] as Map<String, dynamic>
        : data;
    var model = TreatmentPlanModel.fromJson(planMap);

    var invoice = data['invoice'] is Map<String, dynamic>
        ? TreatmentInvoiceModel.fromJson(data['invoice'] as Map<String, dynamic>)
        : model.invoice;

    final payment = data['payment'] is Map<String, dynamic>
        ? TreatmentPlanPaymentModel.fromJson(
            data['payment'] as Map<String, dynamic>,
          )
        : null;

    if (invoice != null && payment != null) {
      final hasPayment = invoice.payments.any((p) => p.id == payment.id);
      invoice = TreatmentInvoiceModel(
        id: invoice.id,
        invoiceNumber: invoice.invoiceNumber,
        treatmentPlanId: invoice.treatmentPlanId,
        sessionCount: invoice.sessionCount,
        sessionFee: invoice.sessionFee,
        subtotal: invoice.subtotal,
        discount: invoice.discount,
        totalAmount: invoice.totalAmount,
        currency: invoice.currency,
        status: 'PAID',
        paymentStatus: 'PAID',
        dueDate: invoice.dueDate,
        paidAt: payment.paidAt ?? invoice.paidAt ?? DateTime.now().toUtc(),
        createdAt: invoice.createdAt,
        payments: hasPayment ? invoice.payments : [...invoice.payments, payment],
      );
    }

    return model.copyWith(invoice: invoice);
  }

  factory TreatmentPlanModel.fromEntity(TreatmentPlan e) => TreatmentPlanModel(
        id: e.id,
        specialistId: e.specialistId,
        specialistName: e.specialistName,
        specialistSpecialty: e.specialistSpecialty,
        specialistAvatarInitials: e.specialistAvatarInitials,
        childId: e.childId,
        childName: e.childName,
        title: e.title,
        description: e.description,
        treatmentGoals: e.treatmentGoals,
        totalSessions: e.totalSessions,
        sessionDurationMinutes: e.sessionDurationMinutes,
        sessionFee: e.sessionFee,
        currency: e.currency,
        subtotal: e.subtotal,
        discount: e.discount,
        totalAmount: e.totalAmount,
        startDate: e.startDate,
        endDate: e.endDate,
        status: e.status,
        motherModificationRequest: e.motherModificationRequest,
        modificationRequestedAt: e.modificationRequestedAt,
        approvedAt: e.approvedAt,
        activatedAt: e.activatedAt,
        completedAt: e.completedAt,
        cancelledAt: e.cancelledAt,
        cancellationReason: e.cancellationReason,
        createdAt: e.createdAt,
        sessions: e.sessions
            .map(TreatmentPlanSessionModel.fromEntity)
            .toList(),
        invoice: e.invoice == null
            ? null
            : TreatmentInvoiceModel.fromEntity(e.invoice!),
        progress: e.progress == null
            ? null
            : TreatmentPlanProgressModel.fromEntity(e.progress!),
        revisionHistory: e.revisionHistory
            .map(TreatmentPlanRevisionModel.fromEntity)
            .toList(),
        frequency: e.frequency,
      );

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
  final List<TreatmentPlanSessionModel> sessions;
  final TreatmentInvoiceModel? invoice;
  final TreatmentPlanProgressModel? progress;
  final List<TreatmentPlanRevisionModel> revisionHistory;
  final String? frequency;

  TreatmentPlanModel copyWith({
    TreatmentPlanStatus? status,
    String? motherModificationRequest,
    DateTime? modificationRequestedAt,
    DateTime? approvedAt,
    DateTime? activatedAt,
    String? cancellationReason,
    TreatmentInvoiceModel? invoice,
    TreatmentPlanProgressModel? progress,
    List<TreatmentPlanRevisionModel>? revisionHistory,
  }) =>
      TreatmentPlanModel(
        id: id,
        specialistId: specialistId,
        specialistName: specialistName,
        specialistSpecialty: specialistSpecialty,
        specialistAvatarInitials: specialistAvatarInitials,
        childId: childId,
        childName: childName,
        title: title,
        description: description,
        treatmentGoals: treatmentGoals,
        totalSessions: totalSessions,
        sessionDurationMinutes: sessionDurationMinutes,
        sessionFee: sessionFee,
        currency: currency,
        subtotal: subtotal,
        discount: discount,
        totalAmount: totalAmount,
        startDate: startDate,
        endDate: endDate,
        status: status ?? this.status,
        motherModificationRequest:
            motherModificationRequest ?? this.motherModificationRequest,
        modificationRequestedAt:
            modificationRequestedAt ?? this.modificationRequestedAt,
        approvedAt: approvedAt ?? this.approvedAt,
        activatedAt: activatedAt ?? this.activatedAt,
        completedAt: completedAt,
        cancelledAt: cancelledAt,
        cancellationReason: cancellationReason ?? this.cancellationReason,
        createdAt: createdAt,
        sessions: sessions,
        invoice: invoice ?? this.invoice,
        progress: progress ?? this.progress,
        revisionHistory: revisionHistory ?? this.revisionHistory,
        frequency: frequency,
      );

  TreatmentPlan toEntity() => TreatmentPlan(
        id: id,
        specialistId: specialistId,
        specialistName: specialistName,
        specialistSpecialty: specialistSpecialty,
        specialistAvatarInitials: specialistAvatarInitials,
        childId: childId,
        childName: childName,
        title: title,
        description: description,
        treatmentGoals: treatmentGoals,
        totalSessions: totalSessions,
        sessionDurationMinutes: sessionDurationMinutes,
        sessionFee: sessionFee,
        currency: currency,
        subtotal: subtotal,
        discount: discount,
        totalAmount: totalAmount,
        startDate: startDate,
        endDate: endDate,
        status: status,
        motherModificationRequest: motherModificationRequest,
        modificationRequestedAt: modificationRequestedAt,
        approvedAt: approvedAt,
        activatedAt: activatedAt,
        completedAt: completedAt,
        cancelledAt: cancelledAt,
        cancellationReason: cancellationReason,
        createdAt: createdAt,
        sessions: sessions.map((s) => s.toEntity()).toList(),
        invoice: invoice?.toEntity(),
        progress: progress?.toEntity(),
        revisionHistory: revisionHistory.map((r) => r.toEntity()).toList(),
        frequency: frequency,
      );
}
