import '../../../../core/result/result.dart';
import '../entities/treatment_plan.dart';

abstract interface class TreatmentPlansRepository {
  Future<Result<List<TreatmentPlan>>> getTreatmentPlans({
    String? childId,
    String? status,
  });

  Future<Result<TreatmentPlan>> getTreatmentPlanById(String planId);

  Future<Result<TreatmentPlan>> approvePlan(String planId);

  Future<Result<TreatmentPlan>> requestModification({
    required String planId,
    required String reason,
    required String requestedChanges,
  });

  Future<Result<TreatmentPlan>> declinePlan({
    required String planId,
    required String reason,
  });

  Future<Result<TreatmentInvoice>> getPlanInvoice(String planId);

  Future<Result<TreatmentPlan>> payPlan({
    required String planId,
    required String paymentMethod,
    required String transactionReference,
  });
}
