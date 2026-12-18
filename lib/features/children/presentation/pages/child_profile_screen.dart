import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/age_calculator.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../domain/entities/child.dart';
import '../cubit/children_cubit.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key, required this.childId});

  final String childId;

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChildrenCubit, ChildrenState>(
      listener: (context, state) {
        if (!state.children.any((c) => c.id == widget.childId) && !_isDeleting) {
          // If the child was deleted or doesn't exist, pop to home
          if (context.mounted && context.canPop()) {
            context.pop();
          }
        }
      },
      builder: (context, state) {
        final child = state.children.cast<Child?>().firstWhere(
              (c) => c?.id == widget.childId,
              orElse: () => null,
            );

        if (child == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Child Profile')),
            body: const Center(
              child: Text('Child profile not found.'),
            ),
          );
        }

        final ageStr = AgeCalculator.formatAge(child.dateOfBirth);
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(child.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit Profile',
                onPressed: () => _showEditDialog(context, child),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Card
                MbCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      MbAvatar.fromName(
                        name: child.name,
                        photoBytes: child.photoBytes,
                        colorIndex: child.avatarColorIndex,
                        radius: 44,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        child.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$ageStr • ${child.sex.displayName}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary100,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          child.ageBand.displayName,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.primary700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Quick Navigation Hub for Child Metrics
                Text(
                  'Child Metrics & Hub',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MetricTile(
                  icon: Icons.checklist_rounded,
                  iconColor: AppColors.primary600,
                  title: 'Developmental Milestones',
                  subtitle: 'Age-calibrated checklist across 4 domains',
                  onTap: () => context.push('/children/${child.id}/milestones'),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MetricTile(
                  icon: Icons.menu_book_rounded,
                  iconColor: AppColors.secondary600,
                  title: 'Observations Diary',
                  subtitle: 'Behavioral and sensory notes & tags',
                  onTap: () => context.push('/children/${child.id}/observations'),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MetricTile(
                  icon: Icons.show_chart_rounded,
                  iconColor: AppColors.terracotta,
                  title: 'Progress Timeline',
                  subtitle: 'Interactive trend chart & assessment history',
                  onTap: () => context.push('/children/${child.id}/progress'),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Additional Actions
                MbButton.secondary(
                  label: 'Add Another Child',
                  icon: Icons.add_rounded,
                  onPressed: () => context.push(AppRoutes.addChildOnboarding),
                ),
                const SizedBox(height: AppSpacing.md),
                MbButton.danger(
                  label: _isDeleting ? 'Deleting...' : 'Delete Child Profile',
                  icon: Icons.delete_outline_rounded,
                  isLoading: _isDeleting,
                  onPressed: _isDeleting ? null : () => _confirmDeleteChild(context, child),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, Child child) {
    final nameController = TextEditingController(text: child.name);
    DateTime selectedDob = child.dateOfBirth;
    BiologicalSex selectedSex = child.sex;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Child Profile'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MbTextField(
                      controller: nameController,
                      label: 'Child\'s Name',
                      hintText: 'Enter name',
                      prefixIcon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Date of Birth: ${selectedDob.toLocal().toString().split(' ')[0]}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.cake_outlined),
                      label: const Text('Change Date of Birth'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDob,
                          firstDate: DateTime.now().subtract(const Duration(days: 365 * 9)),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDob = picked);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SegmentedButton<BiologicalSex>(
                      segments: const [
                        ButtonSegment(
                          value: BiologicalSex.male,
                          label: Text('Boy'),
                          icon: Icon(Icons.male_rounded),
                        ),
                        ButtonSegment(
                          value: BiologicalSex.female,
                          label: Text('Girl'),
                          icon: Icon(Icons.female_rounded),
                        ),
                        ButtonSegment(
                          value: BiologicalSex.other,
                          label: Text('Other'),
                        ),
                      ],
                      selected: {selectedSex},
                      onSelectionChanged: (set) {
                        setDialogState(() => selectedSex = set.first);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final newName = nameController.text.trim();
                    if (newName.isEmpty) return;

                    final updated = child.copyWith(
                      name: newName,
                      dateOfBirth: selectedDob,
                      sex: selectedSex,
                    );
                    Navigator.of(dialogCtx).pop();
                    final cubit = this.context.read<ChildrenCubit>();
                    final result = await cubit.updateChild(updated);
                    if (result is Err<Child> && mounted) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text(result.failure.message)),
                      );
                    }
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteChild(BuildContext context, Child child) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded, color: AppColors.error500, size: 40),
          title: Text('Delete ${child.name}?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'This will permanently delete ${child.name}\'s profile and historical records.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.error50,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.error100),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20, color: AppColors.error600),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Warning: This revokes all specialist data sharing consents and cancels pending appointments.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.error700,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error500),
              onPressed: () async {
                Navigator.of(dialogCtx).pop();
                setState(() => _isDeleting = true);
                final messenger = ScaffoldMessenger.of(this.context);
                final router = GoRouter.of(this.context);
                final cubit = this.context.read<ChildrenCubit>();
                final result = await cubit.deleteChild(child.id);
                if (mounted) {
                  setState(() => _isDeleting = false);
                  if (result is Ok) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('${child.name}\'s profile was removed.')),
                    );
                    router.go(AppRoutes.home);
                  } else if (result is Err<void>) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(result.failure.message)),
                    );
                  }
                }
              },
              child: const Text('Delete Profile'),
            ),
          ],
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MbCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral600),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.neutral400),
        ],
      ),
    );
  }
}
