import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../cubit/booking_flow_cubit.dart';
import '../cubit/booking_flow_state.dart';

class BookingConsentScreen extends StatelessWidget {
  const BookingConsentScreen({
    required this.specialistId,
    super.key,
  });

  final String specialistId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Privacy & Consent Gate'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      bottomNavigationBar: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          return Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: MbButton.primary(
                label: 'Continue to Payment (Step 3 of 3)',
                onPressed: () => context
                    .push('/specialists/$specialistId/book/payment'),
              ),
            ),
          );
        },
      ),
      body: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          final cubit = context.read<BookingFlowCubit>();
          final specName = state.specialist?.name ?? 'the Specialist';
          final childName = state.childName ?? 'your child';

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              _buildStepIndicator(2),
              const SizedBox(height: AppSpacing.lg),
              _buildHeaderBanner(childName, specName),
              const SizedBox(height: AppSpacing.lg),
              _buildConsentMasterCard(context, state, cubit, specName, childName),
              const SizedBox(height: AppSpacing.lg),
              _buildDeclineImpactCard(state.consentGranted),
              const SizedBox(height: AppSpacing.xxl),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStepIndicator(int currentStep) {
    return Row(
      children: [
        _buildStepBadge(1, 'Slots', true),
        Expanded(
          child: Container(
            height: 2,
            color: AppColors.primary,
          ),
        ),
        _buildStepBadge(2, 'Consent', true),
        Expanded(
          child: Container(
            height: 2,
            color: AppColors.outline,
          ),
        ),
        _buildStepBadge(3, 'Payment', false),
      ],
    );
  }

  Widget _buildStepBadge(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.outline,
            ),
          ),
          child: Center(
            child: Text(
              '$step',
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textSecondary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: isActive ? AppColors.primaryDark : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderBanner(String childName, String specName) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.privacy_tip_outlined,
              color: AppColors.primary, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Consent Gate (FR-06 / UC-17)',
                  style: AppTypography.h3.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You have total legal authority. Granting clinical records access to $specName allows faster diagnostic evaluation, but is 100% voluntary and revocable at any time.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentMasterCard(
    BuildContext context,
    BookingFlowState state,
    BookingFlowCubit cubit,
    String specName,
    String childName,
  ) {
    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Share Clinical Records',
                      style: AppTypography.h3,
                    ),
                    Text(
                      'Allow $specName to review records before and during session',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: state.consentGranted,
                activeTrackColor: AppColors.primary,
                onChanged: (val) => cubit.setConsentGranted(val),
              ),
            ],
          ),
          if (state.consentGranted) ...[
            const Divider(height: 24),
            Text(
              'Granular Data Permissions for $childName:',
              style: AppTypography.label,
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildScopeTile(
              title: 'Developmental Milestones',
              subtitle: 'Checklist progress across 4 domains (Physical, Cognitive, Speech, Social)',
              isSelected: state.consentScope.contains('milestones'),
              onTap: () => cubit.toggleConsentScopeItem('milestones'),
            ),
            _buildScopeTile(
              title: 'Observations Diary',
              subtitle: 'Parental behavioral diary entries and mood tags',
              isSelected: state.consentScope.contains('diary'),
              onTap: () => cubit.toggleConsentScopeItem('diary'),
            ),
            _buildScopeTile(
              title: 'Assessment & Triage Scores',
              subtitle: 'M-CHAT-R screening results and Bloom AI recommendations',
              isSelected: state.consentScope.contains('assessments'),
              onTap: () => cubit.toggleConsentScopeItem('assessments'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScopeTile({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTypography.label),
                  Text(subtitle,
                      style: AppTypography.caption
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeclineImpactCard(bool consentGranted) {
    if (consentGranted) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: AppColors.outline),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_clock_outlined,
                size: 20, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'You can revoke access mid-consultation or anytime from the Privacy & Consent Manager (FR-07, FR-09).',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 20, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Record Access Declined',
                  style: AppTypography.h3,
                ),
                const SizedBox(height: 2),
                Text(
                  'The specialist will NOT be able to view past milestones or diary entries. The consultation will proceed purely based on what you discuss live during the session.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
