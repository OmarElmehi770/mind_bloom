import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../domain/entities/consent_record.dart';
import '../cubit/consent_cubit.dart';
import '../cubit/consent_state.dart';

class ConsentManagerScreen extends StatefulWidget {
  const ConsentManagerScreen({super.key});

  @override
  State<ConsentManagerScreen> createState() => _ConsentManagerScreenState();
}

class _ConsentManagerScreenState extends State<ConsentManagerScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ConsentCubit>().loadConsents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Privacy & Consent'),
        centerTitle: false,
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: BlocConsumer<ConsentCubit, ConsentState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ConsentStatus.loading && state.consents.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ConsentStatus.failure && state.consents.isEmpty) {
            return Center(
              child: ErrorView(
                message: state.errorMessage ?? 'Failed to load consent records',
                onRetry: () => context.read<ConsentCubit>().loadConsents(),
              ),
            );
          }

          final consents = state.filteredConsents;

          return RefreshIndicator(
            onRefresh: () => context.read<ConsentCubit>().loadConsents(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _buildLegalNoticeBanner(),
                const SizedBox(height: AppSpacing.lg),
                _buildSummaryStats(state),
                const SizedBox(height: AppSpacing.lg),
                _buildChildFilter(context, state),
                const SizedBox(height: AppSpacing.lg),
                if (consents.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: EmptyState(
                      icon: Icons.shield_outlined,
                      title: 'No Consent Records Found',
                      message:
                          'Consent records will appear here whenever you book a consultation with a specialist.',
                    ),
                  )
                else
                  ...consents.map((c) => _ConsentRecordCard(
                        consent: c,
                        isLoading: state.actionConsentId == c.id,
                        onRevoke: () => _showRevokeDialog(context, c),
                        onRestore: () => _showRestoreDialog(context, c),
                        onEditScope: () => _showEditScopeDialog(context, c),
                        onViewAudit: () => _showAuditLogSheet(context, c),
                      )),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegalNoticeBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: AppColors.primary, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Parental Data Sovereignty (FR-06 / FR-07)',
                  style: AppTypography.h3.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You hold complete legal authority over your child’s developmental observations and medical history. Access can be granted, limited, or revoked instantly at any time.',
                  style: AppTypography.caption.copyWith(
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

  Widget _buildSummaryStats(ConsentState state) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.activeConsentsCount} Active',
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Specialists with access',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md,
              horizontal: AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.card),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.textSecondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.revokedConsentsCount} Revoked',
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Access blocked',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChildFilter(BuildContext context, ConsentState state) {
    final children = <String>{};
    for (final c in state.consents) {
      children.add(c.childName);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          MbChoiceChip(
            label: 'All Children',
            selected: state.selectedChildId == null ||
                state.selectedChildId == 'all',
            onSelected: (_) =>
                context.read<ConsentCubit>().filterByChild('all'),
          ),
          const SizedBox(width: AppSpacing.sm),
          ...children.map((childName) {
            final matching =
                state.consents.firstWhere((c) => c.childName == childName);
            final isSelected = state.selectedChildId == matching.childId;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: MbChoiceChip(
                label: childName,
                selected: isSelected,
                onSelected: (_) => context
                    .read<ConsentCubit>()
                    .filterByChild(isSelected ? 'all' : matching.childId),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showRevokeDialog(BuildContext context, ConsentRecord consent) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.error, size: 24),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Revoke Record Access?',
                style: AppTypography.h3,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${consent.specialistName} will immediately lose access to ${consent.childName}’s milestone checklist and clinical diary.',
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Text(
                'Note: Any scheduled video consultation appointments will remain intact. The specialist can still talk to you during sessions.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            MbTextField(
              controller: reasonController,
              label: 'Reason for Revocation (Optional)',
              hint: 'e.g. Consult concluded, transferring clinic',
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep Access'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final reason = reasonController.text.trim().isNotEmpty
                  ? reasonController.text.trim()
                  : 'Mother revoked clinical record access.';
              final messenger = ScaffoldMessenger.of(context);
              final cubit = context.read<ConsentCubit>();
              Navigator.of(ctx).pop();
              final ok = await cubit.revokeConsent(
                consentId: consent.id,
                reason: reason,
              );
              if (ok) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                        'Access revoked for ${consent.specialistName}. Records locked.'),
                    backgroundColor: AppColors.textPrimary,
                  ),
                );
              }
            },
            child: const Text('Revoke Immediately'),
          ),
        ],
      ),
    );
  }

  void _showRestoreDialog(BuildContext context, ConsentRecord consent) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Record Access?', style: AppTypography.h3),
        content: Text(
          'Allow ${consent.specialistName} to view ${consent.childName}’s developmental milestones and behavioral diary again?',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final cubit = context.read<ConsentCubit>();
              Navigator.of(ctx).pop();
              final ok = await cubit.grantConsent(consentId: consent.id);
              if (ok) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Access restored for ${consent.specialistName}.'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Grant Access'),
          ),
        ],
      ),
    );
  }

  void _showEditScopeDialog(BuildContext context, ConsentRecord consent) {
    final currentScope = Set<String>.from(consent.scope);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return AlertDialog(
            title: const Text('Edit Sharing Scope', style: AppTypography.h3),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select which data categories ${consent.specialistName} is authorized to inspect:',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Milestones Checklist',
                      style: AppTypography.label),
                  subtitle: const Text('Age-band developmental progress',
                      style: AppTypography.caption),
                  value: currentScope.contains('milestones'),
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setDialogState(() {
                      if (val == true) {
                        currentScope.add('milestones');
                      } else {
                        currentScope.remove('milestones');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Observations Diary',
                      style: AppTypography.label),
                  subtitle: const Text('Logged daily parental notes & tags',
                      style: AppTypography.caption),
                  value: currentScope.contains('diary'),
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setDialogState(() {
                      if (val == true) {
                        currentScope.add('diary');
                      } else {
                        currentScope.remove('diary');
                      }
                    });
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Assessment Scores',
                      style: AppTypography.label),
                  subtitle: const Text('M-CHAT-R & triage recommendations',
                      style: AppTypography.caption),
                  value: currentScope.contains('assessments'),
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setDialogState(() {
                      if (val == true) {
                        currentScope.add('assessments');
                      } else {
                        currentScope.remove('assessments');
                      }
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final cubit = context.read<ConsentCubit>();
                  Navigator.of(ctx).pop();
                  final ok = await cubit.updateScope(
                    consentId: consent.id,
                    scope: currentScope.toList(),
                  );
                  if (ok) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Sharing scope updated successfully.'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                },
                child: const Text('Save Scope'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAuditLogSheet(BuildContext context, ConsentRecord consent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          builder: (sheetCtx, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Immutable Audit Trail',
                    style: AppTypography.h2.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Legal activity log for ${consent.specialistName} accessing ${consent.childName}’s records.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (consent.auditLog.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: Text(
                          'No audit entries logged yet.',
                          style: AppTypography.caption,
                        ),
                      ),
                    )
                  else
                    ...consent.auditLog.reversed.map((entry) {
                      final isGranted = entry.action == 'GRANTED';
                      final isRevoked = entry.action == 'REVOKED';

                      Color badgeColor = AppColors.primary;
                      if (isGranted) badgeColor = AppColors.success;
                      if (isRevoked) badgeColor = AppColors.error;

                      return Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: AppColors.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(AppRadii.sm),
                                  ),
                                  child: Text(
                                    entry.action,
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: badgeColor,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${entry.timestamp.year}-${entry.timestamp.month.toString().padLeft(2, '0')}-${entry.timestamp.day.toString().padLeft(2, '0')} ${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              entry.details,
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ConsentRecordCard extends StatelessWidget {
  const _ConsentRecordCard({
    required this.consent,
    required this.isLoading,
    required this.onRevoke,
    required this.onRestore,
    required this.onEditScope,
    required this.onViewAudit,
  });

  final ConsentRecord consent;
  final bool isLoading;
  final VoidCallback onRevoke;
  final VoidCallback onRestore;
  final VoidCallback onEditScope;
  final VoidCallback onViewAudit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: MbCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MbAvatar.fromName(
                  name: consent.specialistName,
                  radius: 22,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consent.specialistName,
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        consent.specialistTitle,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (consent.isGranted)
                  const MbBadge(
                    label: 'Active',
                    foreground: AppColors.success,
                    background: AppColors.successContainer,
                  )
                else
                  const MbBadge(
                    label: 'Revoked',
                    foreground: AppColors.textSecondary,
                    background: AppColors.surfaceMuted,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.child_care_rounded,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Child: ${consent.childName}',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    consent.isGranted ? 'Access Live' : 'Access Blocked',
                    style: AppTypography.caption.copyWith(
                      color: consent.isGranted
                          ? AppColors.success
                          : AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Authorized Records:',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: consent.scope.map((s) {
                String label = s;
                if (s == 'milestones') label = 'Milestones Checklist';
                if (s == 'diary') label = 'Observations Diary';
                if (s == 'assessments') label = 'Assessment Scores';

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: consent.isGranted
                        ? AppColors.primaryContainer.withValues(alpha: 0.5)
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    border: Border.all(
                      color: consent.isGranted
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.outline,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: consent.isGranted
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onViewAudit,
                  icon: const Icon(Icons.history_rounded, size: 16),
                  label: const Text('Audit Trail', style: TextStyle(fontSize: 12)),
                ),
                const Spacer(),
                if (consent.isGranted) ...[
                  TextButton(
                    onPressed: onEditScope,
                    child: const Text('Edit Scope', style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 4),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                    ),
                    onPressed: isLoading ? null : onRevoke,
                    child: isLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Revoke', style: TextStyle(fontSize: 12)),
                  ),
                ] else ...[
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                    ),
                    onPressed: isLoading ? null : onRestore,
                    child: isLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Restore Access',
                            style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
