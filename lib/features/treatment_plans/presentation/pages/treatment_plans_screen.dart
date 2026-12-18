import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/treatment_plan.dart';
import '../cubit/treatment_plans_cubit.dart';
import '../cubit/treatment_plans_state.dart';
import '../widgets/treatment_plan_status_badge.dart';

class TreatmentPlansScreen extends StatefulWidget {
  const TreatmentPlansScreen({super.key});

  @override
  State<TreatmentPlansScreen> createState() => _TreatmentPlansScreenState();
}

class _TreatmentPlansScreenState extends State<TreatmentPlansScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TreatmentPlansCubit>().loadPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Treatment Plans & Invoices'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: BlocBuilder<TreatmentPlansCubit, TreatmentPlansState>(
        builder: (context, state) {
          if (state.status == TreatmentPlansStatus.loading &&
              state.plans.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state.status == TreatmentPlansStatus.failure &&
              state.plans.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? 'Failed to load treatment plans.',
              onRetry: () => context.read<TreatmentPlansCubit>().loadPlans(),
            );
          }

          final filtered = state.filteredPlans;

          return Column(
            children: [
              _buildFilterChips(context, state.selectedFilter),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<TreatmentPlansCubit>().loadPlans(),
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 48),
                            EmptyState(
                              icon: Icons.assignment_turned_in_outlined,
                              title: 'No Treatment Plans Here',
                              message: state.selectedFilter ==
                                      TreatmentPlanFilter.all
                                  ? 'Specialist-proposed care plans and invoices for your children will appear here.'
                                  : 'No plans currently match "${state.selectedFilter.label}".',
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final plan = filtered[index];
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.md),
                              child: _TreatmentPlanCard(
                                plan: plan,
                                onTap: () =>
                                    context.push('/treatment-plans/${plan.id}'),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChips(
    BuildContext context,
    TreatmentPlanFilter selectedFilter,
  ) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: TreatmentPlanFilter.values.map((filter) {
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: MbChoiceChip(
                label: filter.label,
                selected: selectedFilter == filter,
                onSelected: (_) =>
                    context.read<TreatmentPlansCubit>().setFilter(filter),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _TreatmentPlanCard extends StatelessWidget {
  const _TreatmentPlanCard({
    required this.plan,
    required this.onTap,
  });

  final TreatmentPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = plan.progress;

    return MbCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  plan.title,
                  style: AppTypography.h3,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TreatmentPlanStatusBadge(plan.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              MbAvatar.fromName(
                name: plan.specialistName,
                radius: 18,
                colorIndex: 1,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.specialistName,
                      style: AppTypography.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'For ${plan.childName} · ${plan.specialistSpecialty}',
                      style: AppTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: AppColors.outline),
            ),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _MetaMetric(
                  icon: Icons.event_repeat_rounded,
                  label:
                      '${plan.totalSessions} sessions (${plan.sessionDurationMinutes}m)',
                ),
                _MetaMetric(
                  icon: Icons.schedule_rounded,
                  label: plan.displayFrequency,
                ),
                Text(
                  '${plan.totalAmount} ${plan.currency}',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          if (progress != null &&
              (plan.status == TreatmentPlanStatus.active ||
                  plan.status == TreatmentPlanStatus.completed)) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress: ${progress.completedSessions}/${progress.totalSessions} sessions',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${progress.progressPercentage}%',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: LinearProgressIndicator(
                value: (progress.progressPercentage / 100).clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: AppColors.surfaceMuted,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                plan.status.canMotherReview
                    ? 'Review & Respond'
                    : plan.status.canPay
                        ? 'View Invoice & Pay'
                        : 'View Details',
                style: AppTypography.caption.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.primaryDark,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaMetric extends StatelessWidget {
  const _MetaMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
