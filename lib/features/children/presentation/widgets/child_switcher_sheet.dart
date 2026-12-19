import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../domain/entities/child.dart';
import '../cubit/children_cubit.dart';
import '../cubit/children_state.dart';

class ChildSwitcherSheet extends StatelessWidget {
  const ChildSwitcherSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ChildSwitcherSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChildrenCubit, ChildrenState>(
      builder: (context, state) {
        final children = state is ChildrenSuccess
            ? state.children
            : const <Child>[];
        final activeId = state is ChildrenSuccess ? state.activeChildId : null;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Switch Child Profile', style: AppTypography.h2),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Select which child Bloom AI and activities will focus on.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ...children.map((c) {
                  final isSelected = c.id == activeId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: MbCard(
                      onTap: () {
                        context.read<ChildrenCubit>().selectChild(c.id);
                        Navigator.of(context).pop();
                      },
                      border: isSelected
                          ? Border.all(color: AppColors.primary, width: 2)
                          : Border.all(color: AppColors.outline),
                      color: isSelected
                          ? AppColors.primaryContainer.withValues(alpha: 0.35)
                          : AppColors.surface,
                      child: Row(
                        children: [
                          MbAvatar(
                            initial: c.initial,
                            photoBytes: c.photoBytes,
                            colorIndex: c.avatarColorIndex,
                            size: 48,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(c.name, style: AppTypography.h3),
                                    const SizedBox(width: AppSpacing.sm),
                                    Icon(
                                      c.sex.name == 'male'
                                          ? Icons.male_rounded
                                          : Icons.female_rounded,
                                      size: 16,
                                      color: c.sex.name == 'male'
                                          ? AppColors.calAppointment
                                          : AppColors.secondaryDark,
                                    ),
                                  ],
                                ),
                                Text(
                                  '${c.ageLabel} • ${c.ageBand.label}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.md),
                MbButton(
                  label: 'Add Another Child',
                  variant: MbButtonVariant.outline,
                  icon: Icons.add_rounded,
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.addChildOnboarding);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
