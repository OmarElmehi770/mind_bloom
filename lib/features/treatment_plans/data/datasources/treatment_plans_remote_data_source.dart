import '../../../../core/error/exceptions.dart';
import '../../domain/entities/treatment_plan.dart';
import '../models/treatment_plan_model.dart';

abstract interface class TreatmentPlansRemoteDataSource {
  Future<List<TreatmentPlanModel>> getTreatmentPlans({
    String? childId,
    String? status,
  });

  Future<TreatmentPlanModel> getTreatmentPlanById(String planId);

  Future<TreatmentPlanModel> approvePlan(String planId);

  Future<TreatmentPlanModel> requestModification({
    required String planId,
    required String reason,
    required String requestedChanges,
  });

  Future<TreatmentPlanModel> declinePlan({
    required String planId,
    required String reason,
  });

  Future<TreatmentInvoiceModel> getPlanInvoice(String planId);

  Future<TreatmentPlanModel> payPlan({
    required String planId,
    required String paymentMethod,
    required String transactionReference,
  });
}

/// Offline mock fallback for offline development / demo runs.
class MockTreatmentPlansRemoteDataSource
    implements TreatmentPlansRemoteDataSource {
  MockTreatmentPlansRemoteDataSource() : _plans = _seedPlans();

  final List<TreatmentPlanModel> _plans;

  static List<TreatmentPlanModel> _seedPlans() {
    final now = DateTime.now().toUtc();
    return [
      TreatmentPlanModel(
        id: 'mock_plan_1',
        specialistId: 'spec_1',
        specialistName: 'Dr. Mona El-Sayed',
        specialistSpecialty: 'Speech & Language Pathology',
        specialistAvatarInitials: 'MS',
        childId: 'c_adam',
        childName: 'Adam',
        title: 'Expressive Language & Articulation Plan',
        description:
            '4-week structured speech therapy plan focusing on 3-word phrases and clearer consonant articulation.',
        treatmentGoals:
            'Formulate 3-word spontaneous requests and maintain 3-turn vocal exchanges during play.',
        totalSessions: 4,
        sessionDurationMinutes: 45,
        sessionFee: 250,
        currency: 'EGP',
        subtotal: 1000,
        discount: 0,
        totalAmount: 1000,
        startDate: now.add(const Duration(days: 3)),
        endDate: now.add(const Duration(days: 24)),
        status: TreatmentPlanStatus.pendingReview,
        createdAt: now.subtract(const Duration(days: 1)),
        frequency: 'Weekly',
        sessions: [
          for (var i = 0; i < 4; i++)
            TreatmentPlanSessionModel(
              id: 'mock_sess_1_${i + 1}',
              treatmentPlanId: 'mock_plan_1',
              sessionNumber: i + 1,
              scheduledAt: now.add(Duration(days: 3 + i * 7, hours: 10)),
              durationMinutes: 45,
              sessionFee: 250,
              currency: 'EGP',
              status: TreatmentSessionStatus.scheduled,
              notes: 'Week ${i + 1} structured speech & play coaching',
            ),
        ],
      ),
      TreatmentPlanModel(
        id: 'mock_plan_2',
        specialistId: 'spec_2',
        specialistName: 'Dr. Tarek Mansour',
        specialistSpecialty: 'Child Behavioral Psychology',
        specialistAvatarInitials: 'TM',
        childId: 'c_adam',
        childName: 'Adam',
        title: 'Emotional Regulation & Transition Support',
        description:
            '3 structured sessions building calm transition routines for bedtime and preschool.',
        treatmentGoals:
            'Reduce transition meltdowns by 50% using visual timers and co-regulation cues.',
        totalSessions: 3,
        sessionDurationMinutes: 45,
        sessionFee: 300,
        currency: 'EGP',
        subtotal: 900,
        discount: 0,
        totalAmount: 900,
        startDate: now.add(const Duration(days: 5)),
        endDate: now.add(const Duration(days: 19)),
        status: TreatmentPlanStatus.pendingPayment,
        approvedAt: now.subtract(const Duration(hours: 6)),
        createdAt: now.subtract(const Duration(days: 3)),
        frequency: 'Weekly',
        sessions: [
          for (var i = 0; i < 3; i++)
            TreatmentPlanSessionModel(
              id: 'mock_sess_2_${i + 1}',
              treatmentPlanId: 'mock_plan_2',
              sessionNumber: i + 1,
              scheduledAt: now.add(Duration(days: 5 + i * 7, hours: 14)),
              durationMinutes: 45,
              sessionFee: 300,
              currency: 'EGP',
              status: TreatmentSessionStatus.scheduled,
            ),
        ],
        invoice: TreatmentInvoiceModel(
          id: 'mock_inv_2',
          invoiceNumber: 'INV-MOCK-2026-002',
          treatmentPlanId: 'mock_plan_2',
          sessionCount: 3,
          sessionFee: 300,
          subtotal: 900,
          discount: 0,
          totalAmount: 900,
          currency: 'EGP',
          status: 'ISSUED',
          paymentStatus: 'UNPAID',
          createdAt: now.subtract(const Duration(hours: 6)),
        ),
      ),
      TreatmentPlanModel(
        id: 'mock_plan_3',
        specialistId: 'spec_1',
        specialistName: 'Dr. Mona El-Sayed',
        specialistSpecialty: 'Speech & Language Pathology',
        specialistAvatarInitials: 'MS',
        childId: 'c_adam',
        childName: 'Adam',
        title: 'Social Turn-Taking Starter Plan',
        description: 'Foundational joint-attention and greeting practice.',
        treatmentGoals: 'Initiate greetings and respond to name within 2 seconds.',
        totalSessions: 2,
        sessionDurationMinutes: 30,
        sessionFee: 350,
        currency: 'EGP',
        subtotal: 700,
        discount: 0,
        totalAmount: 700,
        startDate: now.subtract(const Duration(days: 7)),
        endDate: now.add(const Duration(days: 7)),
        status: TreatmentPlanStatus.active,
        approvedAt: now.subtract(const Duration(days: 9)),
        activatedAt: now.subtract(const Duration(days: 8)),
        createdAt: now.subtract(const Duration(days: 10)),
        frequency: 'Weekly',
        sessions: [
          TreatmentPlanSessionModel(
            id: 'mock_sess_3_1',
            treatmentPlanId: 'mock_plan_3',
            sessionNumber: 1,
            scheduledAt: now.subtract(const Duration(days: 7)),
            durationMinutes: 30,
            sessionFee: 350,
            currency: 'EGP',
            status: TreatmentSessionStatus.completed,
            completionNote: 'Great joint attention during bubble play.',
            completedAt: now.subtract(const Duration(days: 7)),
          ),
          TreatmentPlanSessionModel(
            id: 'mock_sess_3_2',
            treatmentPlanId: 'mock_plan_3',
            sessionNumber: 2,
            scheduledAt: now.add(const Duration(days: 7)),
            durationMinutes: 30,
            sessionFee: 350,
            currency: 'EGP',
            status: TreatmentSessionStatus.scheduled,
          ),
        ],
        progress: const TreatmentPlanProgressModel(
          totalSessions: 2,
          completedSessions: 1,
          upcomingSessions: 1,
          cancelledSessions: 0,
          remainingSessions: 1,
          progressPercentage: 50,
        ),
        invoice: TreatmentInvoiceModel(
          id: 'mock_inv_3',
          invoiceNumber: 'INV-MOCK-2026-003',
          treatmentPlanId: 'mock_plan_3',
          sessionCount: 2,
          sessionFee: 350,
          subtotal: 700,
          discount: 0,
          totalAmount: 700,
          currency: 'EGP',
          status: 'PAID',
          paymentStatus: 'PAID',
          paidAt: now.subtract(const Duration(days: 8)),
          createdAt: now.subtract(const Duration(days: 9)),
          payments: [
            TreatmentPlanPaymentModel(
              id: 'mock_pay_3',
              amount: 700,
              currency: 'EGP',
              paymentMethod: 'INSTAPAY',
              transactionReference: 'TX-MOCK-700',
              status: 'PAID',
              paidAt: now.subtract(const Duration(days: 8)),
            ),
          ],
        ),
      ),
    ];
  }

  int _indexOrThrow(String planId) {
    final idx = _plans.indexWhere((p) => p.id == planId);
    if (idx < 0) {
      throw NotFoundException('Treatment plan not found: $planId');
    }
    return idx;
  }

  @override
  Future<List<TreatmentPlanModel>> getTreatmentPlans({
    String? childId,
    String? status,
  }) async {
    return _plans.where((p) {
      if (childId != null && childId.isNotEmpty && p.childId != childId) {
        return false;
      }
      if (status != null &&
          status.isNotEmpty &&
          p.status.apiValue != status.toUpperCase()) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<TreatmentPlanModel> getTreatmentPlanById(String planId) async =>
      _plans[_indexOrThrow(planId)];

  @override
  Future<TreatmentPlanModel> approvePlan(String planId) async {
    final idx = _indexOrThrow(planId);
    final current = _plans[idx];
    final now = DateTime.now().toUtc();
    final invoice = TreatmentInvoiceModel(
      id: 'mock_inv_$planId',
      invoiceNumber: 'INV-MOCK-${now.millisecondsSinceEpoch}',
      treatmentPlanId: current.id,
      sessionCount: current.totalSessions,
      sessionFee: current.sessionFee,
      subtotal: current.subtotal,
      discount: current.discount,
      totalAmount: current.totalAmount,
      currency: current.currency,
      status: 'ISSUED',
      paymentStatus: 'UNPAID',
      createdAt: now,
    );
    final updated = current.copyWith(
      status: TreatmentPlanStatus.pendingPayment,
      approvedAt: now,
      invoice: invoice,
    );
    _plans[idx] = updated;
    return updated;
  }

  @override
  Future<TreatmentPlanModel> requestModification({
    required String planId,
    required String reason,
    required String requestedChanges,
  }) async {
    final idx = _indexOrThrow(planId);
    final now = DateTime.now().toUtc();
    final updated = _plans[idx].copyWith(
      status: TreatmentPlanStatus.modificationRequested,
      motherModificationRequest: '$reason — $requestedChanges',
      modificationRequestedAt: now,
    );
    _plans[idx] = updated;
    return updated;
  }

  @override
  Future<TreatmentPlanModel> declinePlan({
    required String planId,
    required String reason,
  }) async {
    final idx = _indexOrThrow(planId);
    final updated = _plans[idx].copyWith(
      status: TreatmentPlanStatus.declined,
      cancellationReason: reason,
    );
    _plans[idx] = updated;
    return updated;
  }

  @override
  Future<TreatmentInvoiceModel> getPlanInvoice(String planId) async {
    final plan = _plans[_indexOrThrow(planId)];
    if (plan.invoice == null) {
      throw const NotFoundException('Invoice has not been generated yet.');
    }
    return plan.invoice!;
  }

  @override
  Future<TreatmentPlanModel> payPlan({
    required String planId,
    required String paymentMethod,
    required String transactionReference,
  }) async {
    final idx = _indexOrThrow(planId);
    final current = _plans[idx];
    final now = DateTime.now().toUtc();
    final baseInvoice = current.invoice ??
        TreatmentInvoiceModel(
          id: 'mock_inv_$planId',
          invoiceNumber: 'INV-MOCK-${now.millisecondsSinceEpoch}',
          treatmentPlanId: current.id,
          sessionCount: current.totalSessions,
          sessionFee: current.sessionFee,
          subtotal: current.subtotal,
          discount: current.discount,
          totalAmount: current.totalAmount,
          currency: current.currency,
          status: 'ISSUED',
          paymentStatus: 'UNPAID',
          createdAt: now,
        );
    final paidInvoice = TreatmentInvoiceModel(
      id: baseInvoice.id,
      invoiceNumber: baseInvoice.invoiceNumber,
      treatmentPlanId: baseInvoice.treatmentPlanId,
      sessionCount: baseInvoice.sessionCount,
      sessionFee: baseInvoice.sessionFee,
      subtotal: baseInvoice.subtotal,
      discount: baseInvoice.discount,
      totalAmount: baseInvoice.totalAmount,
      currency: baseInvoice.currency,
      status: 'PAID',
      paymentStatus: 'PAID',
      dueDate: baseInvoice.dueDate,
      paidAt: now,
      createdAt: baseInvoice.createdAt,
      payments: [
        ...baseInvoice.payments,
        TreatmentPlanPaymentModel(
          id: 'mock_pay_${now.millisecondsSinceEpoch}',
          amount: baseInvoice.totalAmount,
          currency: baseInvoice.currency,
          paymentMethod: paymentMethod,
          transactionReference: transactionReference,
          status: 'PAID',
          paidAt: now,
        ),
      ],
    );
    final updated = current.copyWith(
      status: TreatmentPlanStatus.active,
      activatedAt: now,
      invoice: paidInvoice,
      progress: TreatmentPlanProgressModel(
        totalSessions: current.totalSessions,
        completedSessions: 0,
        upcomingSessions: current.totalSessions,
        cancelledSessions: 0,
        remainingSessions: current.totalSessions,
        progressPercentage: 0,
      ),
    );
    _plans[idx] = updated;
    return updated;
  }
}
