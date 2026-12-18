import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/treatment_plan.dart';
import '../../domain/repositories/treatment_plans_repository.dart';
import 'treatment_plans_state.dart';

class TreatmentPlansCubit extends Cubit<TreatmentPlansState> {
  TreatmentPlansCubit(this._repository) : super(const TreatmentPlansState());

  final TreatmentPlansRepository _repository;

  Future<void> loadPlans({String? childId}) async {
    emit(state.copyWith(status: TreatmentPlansStatus.loading, clearError: true));
    final result = await _repository.getTreatmentPlans(childId: childId);
    result.when(
      success: (data) => emit(
        state.copyWith(
          status: TreatmentPlansStatus.success,
          plans: data,
          clearError: true,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: TreatmentPlansStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  void setFilter(TreatmentPlanFilter filter) {
    emit(state.copyWith(selectedFilter: filter));
  }

  Future<void> loadPlanDetail(String planId) async {
    emit(state.copyWith(isLoadingDetail: true, clearError: true));
    final previous = _findExistingPlan(planId);
    final result = await _repository.getTreatmentPlanById(planId);
    result.when(
      success: (plan) {
        final merged = _mergePlan(plan, previous);
        emit(
          state.copyWith(
            isLoadingDetail: false,
            selectedPlan: merged,
            activeInvoice: merged.invoice,
            clearInvoice: merged.invoice == null,
            plans: _upsertPlanList(merged),
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          isLoadingDetail: false,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> loadInvoice(String planId) async {
    emit(state.copyWith(isLoadingInvoice: true, clearError: true));

    if (state.selectedPlan?.id != planId) {
      try {
        final detailRes = await _repository.getTreatmentPlanById(planId);
        detailRes.when(
          success: (plan) {
            final merged = _mergePlan(plan, _findExistingPlan(planId));
            emit(
              state.copyWith(
                selectedPlan: merged,
                plans: _upsertPlanList(merged),
              ),
            );
          },
          failure: (_) {},
        );
      } catch (_) {}
    }

    final result = await _repository.getPlanInvoice(planId);
    result.when(
      success: (invoice) {
        final currentPlan = _findExistingPlan(planId);
        final updatedPlan = currentPlan?.copyWith(invoice: invoice);
        emit(
          state.copyWith(
            isLoadingInvoice: false,
            activeInvoice: invoice,
            selectedPlan: updatedPlan ?? state.selectedPlan,
            plans: updatedPlan != null ? _upsertPlanList(updatedPlan) : state.plans,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          isLoadingInvoice: false,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<bool> approvePlan(String planId) async {
    emit(
      state.copyWith(
        isSubmittingAction: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final previous = _findExistingPlan(planId);
    final result = await _repository.approvePlan(planId);
    return result.when(
      success: (updated) async {
        var merged = _mergePlan(updated, previous);
        merged = await _refreshDetailQuietly(planId, merged);
        emit(
          state.copyWith(
            isSubmittingAction: false,
            selectedPlan: merged,
            activeInvoice: merged.invoice,
            plans: _upsertPlanList(merged),
            actionSuccessMessage:
                'Plan approved! Review your invoice to activate sessions.',
          ),
        );
        return true;
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSubmittingAction: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> requestModification({
    required String planId,
    required String reason,
    required String requestedChanges,
  }) async {
    emit(
      state.copyWith(
        isSubmittingAction: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final previous = _findExistingPlan(planId);
    final result = await _repository.requestModification(
      planId: planId,
      reason: reason,
      requestedChanges: requestedChanges,
    );
    return result.when(
      success: (updated) async {
        var merged = _mergePlan(updated, previous);
        merged = await _refreshDetailQuietly(planId, merged);
        emit(
          state.copyWith(
            isSubmittingAction: false,
            selectedPlan: merged,
            plans: _upsertPlanList(merged),
            actionSuccessMessage:
                'Schedule modification request sent to your specialist.',
          ),
        );
        return true;
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSubmittingAction: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> declinePlan({
    required String planId,
    required String reason,
  }) async {
    emit(
      state.copyWith(
        isSubmittingAction: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final previous = _findExistingPlan(planId);
    final result = await _repository.declinePlan(planId: planId, reason: reason);
    return result.when(
      success: (updated) async {
        var merged = _mergePlan(updated, previous);
        merged = await _refreshDetailQuietly(planId, merged);
        emit(
          state.copyWith(
            isSubmittingAction: false,
            selectedPlan: merged,
            plans: _upsertPlanList(merged),
            actionSuccessMessage: 'Treatment plan declined.',
          ),
        );
        return true;
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSubmittingAction: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  Future<bool> payPlan({
    required String planId,
    required String paymentMethod,
    required String transactionReference,
  }) async {
    emit(
      state.copyWith(
        isSubmittingAction: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    final previous = _findExistingPlan(planId);
    final previousInvoice = previous?.invoice ?? state.activeInvoice;
    final result = await _repository.payPlan(
      planId: planId,
      paymentMethod: paymentMethod,
      transactionReference: transactionReference,
    );
    return result.when(
      success: (updated) async {
        var merged = _mergePlan(updated, previous);
        if (merged.invoice == null && previousInvoice != null) {
          merged = merged.copyWith(
            invoice: TreatmentInvoice(
              id: previousInvoice.id,
              invoiceNumber: previousInvoice.invoiceNumber,
              treatmentPlanId: previousInvoice.treatmentPlanId,
              sessionCount: previousInvoice.sessionCount,
              sessionFee: previousInvoice.sessionFee,
              subtotal: previousInvoice.subtotal,
              discount: previousInvoice.discount,
              totalAmount: previousInvoice.totalAmount,
              currency: previousInvoice.currency,
              status: 'PAID',
              paymentStatus: 'PAID',
              dueDate: previousInvoice.dueDate,
              paidAt: DateTime.now().toUtc(),
              createdAt: previousInvoice.createdAt,
              payments: [
                ...previousInvoice.payments,
                TreatmentPlanPayment(
                  id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
                  amount: previousInvoice.totalAmount,
                  currency: previousInvoice.currency,
                  paymentMethod: paymentMethod,
                  transactionReference: transactionReference,
                  status: 'PAID',
                  paidAt: DateTime.now().toUtc(),
                ),
              ],
            ),
          );
        }

        merged = await _refreshDetailQuietly(planId, merged);

        var latestInvoice = merged.invoice ?? state.activeInvoice;
        try {
          final invRes = await _repository.getPlanInvoice(planId);
          invRes.when(
            success: (inv) {
              latestInvoice = inv;
              merged = merged.copyWith(invoice: inv);
            },
            failure: (_) {},
          );
        } catch (_) {}

        emit(
          state.copyWith(
            isSubmittingAction: false,
            selectedPlan: merged,
            activeInvoice: latestInvoice,
            plans: _upsertPlanList(merged),
            actionSuccessMessage:
                'Payment confirmed! Your treatment sessions are now active in your calendar.',
          ),
        );
        return true;
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSubmittingAction: false,
            errorMessage: failure.message,
          ),
        );
        return false;
      },
    );
  }

  void clearMessages() {
    if (state.errorMessage != null || state.actionSuccessMessage != null) {
      emit(state.copyWith(clearError: true, clearSuccess: true));
    }
  }

  TreatmentPlan? _findExistingPlan(String planId) {
    if (state.selectedPlan?.id == planId) return state.selectedPlan;
    for (final p in state.plans) {
      if (p.id == planId) return p;
    }
    return null;
  }

  List<TreatmentPlan> _upsertPlanList(TreatmentPlan updated) {
    final idx = state.plans.indexWhere((p) => p.id == updated.id);
    if (idx < 0) return [updated, ...state.plans];
    final next = [...state.plans];
    next[idx] = updated;
    return next;
  }

  Future<TreatmentPlan> _refreshDetailQuietly(
    String planId,
    TreatmentPlan current,
  ) async {
    try {
      final detail = await _repository.getTreatmentPlanById(planId);
      final resolved = detail.when(
        success: (full) => _mergePlan(full, current),
        failure: (_) => current,
      );
      return resolved;
    } catch (_) {
      return current;
    }
  }

  TreatmentPlan _mergePlan(TreatmentPlan incoming, TreatmentPlan? previous) {
    if (previous == null) return incoming;
    final keepTitle =
        incoming.title == 'Treatment Plan' && previous.title != 'Treatment Plan';
    final keepSpecialist = incoming.specialistName == 'Specialist' &&
        previous.specialistName != 'Specialist';
    final keepChild =
        incoming.childName == 'Child' && previous.childName != 'Child';

    return TreatmentPlan(
      id: incoming.id.isNotEmpty ? incoming.id : previous.id,
      specialistId: incoming.specialistId.isNotEmpty
          ? incoming.specialistId
          : previous.specialistId,
      specialistName:
          keepSpecialist ? previous.specialistName : incoming.specialistName,
      specialistSpecialty: keepSpecialist
          ? previous.specialistSpecialty
          : incoming.specialistSpecialty,
      specialistAvatarInitials: keepSpecialist
          ? previous.specialistAvatarInitials
          : incoming.specialistAvatarInitials,
      childId:
          incoming.childId.isNotEmpty ? incoming.childId : previous.childId,
      childName: keepChild ? previous.childName : incoming.childName,
      title: keepTitle ? previous.title : incoming.title,
      description: incoming.description ?? previous.description,
      treatmentGoals: incoming.treatmentGoals ?? previous.treatmentGoals,
      totalSessions: incoming.totalSessions > 0
          ? incoming.totalSessions
          : previous.totalSessions,
      sessionDurationMinutes: incoming.sessionDurationMinutes > 0
          ? incoming.sessionDurationMinutes
          : previous.sessionDurationMinutes,
      sessionFee:
          incoming.sessionFee > 0 ? incoming.sessionFee : previous.sessionFee,
      currency: incoming.currency.isNotEmpty ? incoming.currency : previous.currency,
      subtotal: incoming.subtotal > 0 ? incoming.subtotal : previous.subtotal,
      discount: incoming.discount,
      totalAmount:
          incoming.totalAmount > 0 ? incoming.totalAmount : previous.totalAmount,
      startDate: incoming.startDate ?? previous.startDate,
      endDate: incoming.endDate ?? previous.endDate,
      status: incoming.status,
      motherModificationRequest:
          incoming.motherModificationRequest ?? previous.motherModificationRequest,
      modificationRequestedAt:
          incoming.modificationRequestedAt ?? previous.modificationRequestedAt,
      approvedAt: incoming.approvedAt ?? previous.approvedAt,
      activatedAt: incoming.activatedAt ?? previous.activatedAt,
      completedAt: incoming.completedAt ?? previous.completedAt,
      cancelledAt: incoming.cancelledAt ?? previous.cancelledAt,
      cancellationReason:
          incoming.cancellationReason ?? previous.cancellationReason,
      createdAt: previous.createdAt,
      sessions:
          incoming.sessions.isNotEmpty ? incoming.sessions : previous.sessions,
      invoice: incoming.invoice ?? previous.invoice,
      progress: incoming.progress ?? previous.progress,
      revisionHistory: incoming.revisionHistory.isNotEmpty
          ? incoming.revisionHistory
          : previous.revisionHistory,
      frequency: incoming.frequency ?? previous.frequency,
    );
  }
}
