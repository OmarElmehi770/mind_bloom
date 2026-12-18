import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../domain/entities/treatment_plan.dart';
import '../cubit/treatment_plans_cubit.dart';
import '../cubit/treatment_plans_state.dart';
import '../widgets/treatment_plan_status_badge.dart';

class TreatmentPlanDetailScreen extends StatefulWidget {
  const TreatmentPlanDetailScreen({
    required this.planId,
    super.key,
  });

  final String planId;

  @override
  State<TreatmentPlanDetailScreen> createState() =>
      _TreatmentPlanDetailScreenState();
}

class _TreatmentPlanDetailScreenState extends State<TreatmentPlanDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TreatmentPlansCubit>().loadPlanDetail(widget.planId);
  }

  TreatmentPlan? _resolvePlan(TreatmentPlansState state) {
    if (state.selectedPlan?.id == widget.planId) {
      return state.selectedPlan;
    }
    for (final p in state.plans) {
      if (p.id == widget.planId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TreatmentPlansCubit, TreatmentPlansState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
          context.read<TreatmentPlansCubit>().clearMessages();
        } else if (state.actionSuccessMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.actionSuccessMessage!),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<TreatmentPlansCubit>().clearMessages();
        }
      },
      builder: (context, state) {
        final plan = _resolvePlan(state);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Treatment Plan Details'),
            backgroundColor: AppColors.surface,
            elevation: 0,
          ),
          bottomNavigationBar: plan == null
              ? null
              : _buildBottomActions(context, state, plan),
          body: Builder(
            builder: (context) {
              if (state.isLoadingDetail && plan == null) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }
              if (plan == null) {
                return ErrorView(
                  message: state.errorMessage ??
                      'Unable to load this treatment plan.',
                  onRetry: () => context
                      .read<TreatmentPlansCubit>()
                      .loadPlanDetail(widget.planId),
                );
              }

              return RefreshIndicator(
                onRefresh: () => context
                    .read<TreatmentPlansCubit>()
                    .loadPlanDetail(widget.planId),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    _buildOverviewCard(plan),
                    if (plan.progress != null &&
                        (plan.status == TreatmentPlanStatus.active ||
                            plan.status == TreatmentPlanStatus.completed)) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildProgressCard(plan.progress!),
                    ],
                    if ((plan.treatmentGoals != null &&
                            plan.treatmentGoals!.trim().isNotEmpty) ||
                        (plan.description != null &&
                            plan.description!.trim().isNotEmpty)) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildClinicalGoalsCard(plan),
                    ],
                    if (plan.motherModificationRequest != null &&
                        plan.motherModificationRequest!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildNoticeBanner(
                        title: 'Modification Request Submitted',
                        body: plan.motherModificationRequest!,
                        color: AppColors.secondaryDark,
                        bgColor: AppColors.secondaryContainer,
                        icon: Icons.tune_rounded,
                      ),
                    ],
                    if (plan.cancellationReason != null &&
                        plan.cancellationReason!.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildNoticeBanner(
                        title: plan.status == TreatmentPlanStatus.declined
                            ? 'Plan Declined Reason'
                            : 'Cancellation Reason',
                        body: plan.cancellationReason!,
                        color: AppColors.error,
                        bgColor: AppColors.errorContainer,
                        icon: Icons.info_outline_rounded,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _buildSessionsCard(plan),
                    if (plan.revisionHistory.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildRevisionHistoryCard(plan.revisionHistory),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(TreatmentPlan plan) {
    final dateFmt = DateFormat('MMM d, y');
    final windowText = (plan.startDate != null && plan.endDate != null)
        ? '${dateFmt.format(plan.startDate!.toLocal())} – ${dateFmt.format(plan.endDate!.toLocal())}'
        : null;

    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(plan.title, style: AppTypography.h2)),
              const SizedBox(width: AppSpacing.sm),
              TreatmentPlanStatusBadge(plan.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              MbAvatar.fromName(
                name: plan.specialistName,
                radius: 22,
                colorIndex: 1,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.specialistName, style: AppTypography.h3),
                    Text(
                      plan.specialistSpecialty,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          _DetailRow(label: 'Child', value: plan.childName),
          _DetailRow(
            label: 'Sessions',
            value:
                '${plan.totalSessions} × ${plan.sessionDurationMinutes} min',
          ),
          _DetailRow(label: 'Frequency', value: plan.displayFrequency),
          if (windowText != null)
            _DetailRow(label: 'Schedule Window', value: windowText),
          _DetailRow(
            label: 'Per-Session Fee',
            value: '${plan.sessionFee} ${plan.currency}',
          ),
          if (plan.discount > 0)
            _DetailRow(
              label: 'Discount',
              value: '-${plan.discount} ${plan.currency}',
            ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Plan Fee', style: AppTypography.label),
              Text(
                '${plan.totalAmount} ${plan.currency}',
                style: AppTypography.h2.copyWith(color: AppColors.primaryDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(TreatmentPlanProgress progress) {
    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Care Progress', style: AppTypography.h3),
              Text(
                '${progress.progressPercentage}% Complete',
                style: AppTypography.label.copyWith(color: AppColors.primaryDark),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: (progress.progressPercentage / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                'Completed: ${progress.completedSessions}',
                style: AppTypography.caption,
              ),
              Text(
                'Upcoming: ${progress.upcomingSessions}',
                style: AppTypography.caption,
              ),
              Text(
                'Remaining: ${progress.remainingSessions}',
                style: AppTypography.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClinicalGoalsCard(TreatmentPlan plan) {
    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Clinical Summary & Goals', style: AppTypography.h3),
          if (plan.description != null &&
              plan.description!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              plan.description!,
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ],
          if (plan.treatmentGoals != null &&
              plan.treatmentGoals!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target Goals',
                    style: AppTypography.label.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.treatmentGoals!,
                    style: AppTypography.body.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoticeBanner({
    required String title,
    required String body,
    required Color color,
    required Color bgColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.label.copyWith(color: color),
                ),
                const SizedBox(height: 4),
                Text(body, style: AppTypography.body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsCard(TreatmentPlan plan) {
    final sessionFmt = DateFormat('EEE, MMM d, y · hh:mm a');
    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Session Breakdown (${plan.sessions.length})',
            style: AppTypography.h3,
          ),
          const SizedBox(height: AppSpacing.md),
          if (plan.sessions.isEmpty)
            Text(
              'Detailed session schedule will appear here once sessions are assigned.',
              style: AppTypography.caption,
            )
          else
            ...plan.sessions.map((session) {
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Session #${session.sessionNumber}',
                            style: AppTypography.label,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        TreatmentSessionStatusBadge(session.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sessionFmt.format(session.scheduledAt.toLocal()),
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${session.durationMinutes} mins · ${session.sessionFee} ${session.currency}',
                      style: AppTypography.caption,
                    ),
                    if (session.notes != null &&
                        session.notes!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        session.notes!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                    if (session.completionNote != null &&
                        session.completionNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Outcome: ${session.completionNote!}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRevisionHistoryCard(List<TreatmentPlanRevision> history) {
    final fmt = DateFormat('MMM d · HH:mm');
    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Plan History', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.md),
          ...history.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.fiber_manual_record_rounded,
                    size: 10,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.note?.isNotEmpty == true
                              ? item.note!
                              : item.action,
                          style: AppTypography.body,
                        ),
                        Text(
                          '${item.actorRole ?? 'System'} · ${fmt.format(item.createdAt.toLocal())}',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget? _buildBottomActions(
    BuildContext context,
    TreatmentPlansState state,
    TreatmentPlan plan,
  ) {
    if (plan.status.canMotherReview) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MbButton.primary(
                label: 'Approve Plan',
                icon: Icons.check_circle_outline_rounded,
                isLoading: state.isSubmittingAction,
                onPressed: state.isSubmittingAction
                    ? null
                    : () => context
                        .read<TreatmentPlansCubit>()
                        .approvePlan(plan.id),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: MbButton.outline(
                      label: 'Request Modification',
                      compact: true,
                      onPressed: state.isSubmittingAction
                          ? null
                          : () => _showRequestModificationDialog(context, plan),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: MbButton.danger(
                      label: 'Decline',
                      compact: true,
                      onPressed: state.isSubmittingAction
                          ? null
                          : () => _showDeclineDialog(context, plan),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (plan.status.canPay) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: MbButton.primary(
            label: 'View Invoice & Pay (${plan.totalAmount} ${plan.currency})',
            icon: Icons.receipt_long_rounded,
            onPressed: () =>
                context.push('/treatment-plans/${plan.id}/invoice'),
          ),
        ),
      );
    }

    if (plan.invoice != null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: MbButton.outline(
            label: 'View Invoice & Receipt',
            icon: Icons.receipt_outlined,
            onPressed: () =>
                context.push('/treatment-plans/${plan.id}/invoice'),
          ),
        ),
      );
    }

    return null;
  }

  void _showRequestModificationDialog(
    BuildContext context,
    TreatmentPlan plan,
  ) {
    final formKey = GlobalKey<FormState>();
    final reasonController = TextEditingController();
    final changesController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request Modification', style: AppTypography.h3),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ask ${plan.specialistName} to adjust the session dates or times.',
                  style: AppTypography.body
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.md),
                MbTextField(
                  controller: reasonController,
                  label: 'Reason',
                  hint: 'e.g. Conflicts with school pickup hours',
                  isRequired: true,
                  maxLines: 2,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please provide a reason'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                MbTextField(
                  controller: changesController,
                  label: 'Requested Changes',
                  hint: 'e.g. Prefer Tuesday & Thursday slots after 15:00',
                  isRequired: true,
                  maxLines: 3,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please specify your preferred changes'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final reason = reasonController.text.trim();
              final changes = changesController.text.trim();
              final cubit = context.read<TreatmentPlansCubit>();
              Navigator.of(ctx).pop();
              await cubit.requestModification(
                planId: plan.id,
                reason: reason,
                requestedChanges: changes,
              );
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  void _showDeclineDialog(BuildContext context, TreatmentPlan plan) {
    final formKey = GlobalKey<FormState>();
    final reasonController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline Treatment Plan?', style: AppTypography.h3),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Let ${plan.specialistName} know why you are declining "${plan.title}".',
                  style: AppTypography.body
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.md),
                MbTextField(
                  controller: reasonController,
                  label: 'Decline Reason',
                  hint: 'e.g. Family schedule changed',
                  isRequired: true,
                  maxLines: 2,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please provide a reason'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep Plan'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final reason = reasonController.text.trim();
              final cubit = context.read<TreatmentPlansCubit>();
              Navigator.of(ctx).pop();
              await cubit.declinePlan(planId: plan.id, reason: reason);
            },
            child: const Text('Decline Plan'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.caption),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              style: AppTypography.label,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
