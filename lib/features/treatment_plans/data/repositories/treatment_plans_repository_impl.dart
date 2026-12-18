import '../../../../core/result/result.dart';
import '../../domain/entities/treatment_plan.dart';
import '../../domain/repositories/treatment_plans_repository.dart';
import '../datasources/treatment_plans_remote_data_source.dart';

class TreatmentPlansRepositoryImpl implements TreatmentPlansRepository {
  const TreatmentPlansRepositoryImpl(this._remoteDataSource);

  final TreatmentPlansRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<TreatmentPlan>>> getTreatmentPlans({
    String? childId,
    String? status,
  }) =>
      guard(() async {
        final models = await _remoteDataSource.getTreatmentPlans(
          childId: childId,
          status: status,
        );
        return models.map((m) => m.toEntity()).toList();
      });

  @override
  Future<Result<TreatmentPlan>> getTreatmentPlanById(String planId) =>
      guard(() async {
        final model = await _remoteDataSource.getTreatmentPlanById(planId);
        return model.toEntity();
      });

  @override
  Future<Result<TreatmentPlan>> approvePlan(String planId) => guard(() async {
        final model = await _remoteDataSource.approvePlan(planId);
        return model.toEntity();
      });

  @override
  Future<Result<TreatmentPlan>> requestModification({
    required String planId,
    required String reason,
    required String requestedChanges,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.requestModification(
          planId: planId,
          reason: reason,
          requestedChanges: requestedChanges,
        );
        return model.toEntity();
      });

  @override
  Future<Result<TreatmentPlan>> declinePlan({
    required String planId,
    required String reason,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.declinePlan(
          planId: planId,
          reason: reason,
        );
        return model.toEntity();
      });

  @override
  Future<Result<TreatmentInvoice>> getPlanInvoice(String planId) =>
      guard(() async {
        final model = await _remoteDataSource.getPlanInvoice(planId);
        return model.toEntity();
      });

  @override
  Future<Result<TreatmentPlan>> payPlan({
    required String planId,
    required String paymentMethod,
    required String transactionReference,
  }) =>
      guard(() async {
        final model = await _remoteDataSource.payPlan(
          planId: planId,
          paymentMethod: paymentMethod,
          transactionReference: transactionReference,
        );
        return model.toEntity();
      });
}
