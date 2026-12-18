import 'package:equatable/equatable.dart';

import '../../domain/entities/treatment_plan.dart';

enum TreatmentPlansStatus { initial, loading, success, failure }

enum TreatmentPlanFilter {
  all('All'),
  pendingReview('Pending Review'),
  pendingPayment('Pending Payment'),
  active('Active'),
  modificationRequested('Modification Requested'),
  declined('Declined'),
  completed('Completed');

  const TreatmentPlanFilter(this.label);

  final String label;
}

class TreatmentPlansState extends Equatable {
  const TreatmentPlansState({
    this.status = TreatmentPlansStatus.initial,
    this.plans = const [],
    this.selectedFilter = TreatmentPlanFilter.all,
    this.selectedPlan,
    this.isLoadingDetail = false,
    this.activeInvoice,
    this.isLoadingInvoice = false,
    this.isSubmittingAction = false,
    this.errorMessage,
    this.actionSuccessMessage,
  });

  final TreatmentPlansStatus status;
  final List<TreatmentPlan> plans;
  final TreatmentPlanFilter selectedFilter;
  final TreatmentPlan? selectedPlan;
  final bool isLoadingDetail;
  final TreatmentInvoice? activeInvoice;
  final bool isLoadingInvoice;
  final bool isSubmittingAction;
  final String? errorMessage;
  final String? actionSuccessMessage;

  List<TreatmentPlan> get filteredPlans {
    return switch (selectedFilter) {
      TreatmentPlanFilter.all => plans,
      TreatmentPlanFilter.pendingReview => plans
          .where((p) => p.status == TreatmentPlanStatus.pendingReview)
          .toList(),
      TreatmentPlanFilter.pendingPayment => plans
          .where((p) =>
              p.status == TreatmentPlanStatus.pendingPayment ||
              p.status == TreatmentPlanStatus.approved)
          .toList(),
      TreatmentPlanFilter.active =>
        plans.where((p) => p.status == TreatmentPlanStatus.active).toList(),
      TreatmentPlanFilter.modificationRequested => plans
          .where((p) => p.status == TreatmentPlanStatus.modificationRequested)
          .toList(),
      TreatmentPlanFilter.declined => plans
          .where((p) =>
              p.status == TreatmentPlanStatus.declined ||
              p.status == TreatmentPlanStatus.cancelled)
          .toList(),
      TreatmentPlanFilter.completed => plans
          .where((p) => p.status == TreatmentPlanStatus.completed)
          .toList(),
    };
  }

  TreatmentPlansState copyWith({
    TreatmentPlansStatus? status,
    List<TreatmentPlan>? plans,
    TreatmentPlanFilter? selectedFilter,
    TreatmentPlan? selectedPlan,
    bool? isLoadingDetail,
    TreatmentInvoice? activeInvoice,
    bool? isLoadingInvoice,
    bool? isSubmittingAction,
    String? errorMessage,
    String? actionSuccessMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearInvoice = false,
    bool clearSelectedPlan = false,
  }) {
    return TreatmentPlansState(
      status: status ?? this.status,
      plans: plans ?? this.plans,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedPlan:
          clearSelectedPlan ? null : (selectedPlan ?? this.selectedPlan),
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      activeInvoice:
          clearInvoice ? null : (activeInvoice ?? this.activeInvoice),
      isLoadingInvoice: isLoadingInvoice ?? this.isLoadingInvoice,
      isSubmittingAction: isSubmittingAction ?? this.isSubmittingAction,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionSuccessMessage: clearSuccess
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        plans,
        selectedFilter,
        selectedPlan,
        isLoadingDetail,
        activeInvoice,
        isLoadingInvoice,
        isSubmittingAction,
        errorMessage,
        actionSuccessMessage,
      ];
}
