import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/age_calculator.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/child.dart';
import '../../domain/entities/milestone.dart';
import '../cubit/children_cubit.dart';
import '../cubit/children_state.dart';
import '../cubit/milestones_cubit.dart';
import '../cubit/milestones_state.dart';

class MilestonesScreen extends StatelessWidget {
  const MilestonesScreen({super.key, this.childId});

  final String? childId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MilestonesCubit>(),
      child: _MilestonesView(childId: childId),
    );
  }
}

class _MilestonesView extends StatefulWidget {
  const _MilestonesView({this.childId});

  final String? childId;

  @override
  State<_MilestonesView> createState() => _MilestonesViewState();
}

class _MilestonesViewState extends State<_MilestonesView> {
  MilestoneDomain? _selectedDomain;
  String? _lastLoadedChildId;

  void _syncChildMilestones(String? effectiveChildId) {
    if (effectiveChildId == null) return;
    if (effectiveChildId != _lastLoadedChildId) {
      _lastLoadedChildId = effectiveChildId;
      context.read<MilestonesCubit>().loadMilestones(effectiveChildId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final childrenState = context.watch<ChildrenCubit>().state;
    final children = childrenState is ChildrenSuccess
        ? childrenState.children
        : const <Child>[];
    final activeChild = childrenState is ChildrenSuccess
        ? childrenState.activeChild
        : null;
    final effectiveChildId = widget.childId ?? activeChild?.id;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncChildMilestones(effectiveChildId);
      }
    });

    if (effectiveChildId == null) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.childId != null,
          title: const Text('Milestones'),
        ),
        body: Center(
          child: MbEmptyState(
            icon: Icons.child_care_rounded,
            title: 'No Child Selected',
            message: 'Add a child profile to track developmental milestones.',
            actionLabel: 'Add Child',
            onAction: () => context.push(AppRoutes.childrenNew),
          ),
        ),
      );
    }

    final child = children.cast<Child?>().firstWhere(
      (c) => c?.id == effectiveChildId,
      orElse: () => null,
    );

    final childName = child?.name ?? 'Child';
    final ageBand = child?.ageBand ?? AgeBand.toddler;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.childId != null,
        title: Text('$childName\'s Milestones'),
      ),
      body: BlocConsumer<MilestonesCubit, MilestonesState>(
        listener: (context, state) {
          if (state is MilestonesSuccess && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state is MilestonesInitial || state is MilestonesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MilestonesError) {
            return Center(
              child: MbEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Unable to Load Milestones',
                message: state.message,
                actionLabel: 'Retry',
                onAction: () => context.read<MilestonesCubit>().loadMilestones(
                  effectiveChildId,
                ),
              ),
            );
          }

          final successState = state as MilestonesSuccess;
          final ageBandMilestones = successState.forAgeBand(ageBand);
          final showingAllFallback =
              ageBandMilestones.isEmpty && successState.milestones.isNotEmpty;
          final activeMilestones = showingAllFallback
              ? successState.milestones
              : ageBandMilestones;
          final total = activeMilestones.length;
          final completed = activeMilestones.where((m) => m.isCompleted).length;
          final progress = total == 0 ? 0.0 : completed / total;

          final filteredList = _selectedDomain == null
              ? activeMilestones
              : activeMilestones
                    .where((m) => m.domain == _selectedDomain)
                    .toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: MbCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: CircularProgressIndicator(
                                    value: progress,
                                    strokeWidth: 6,
                                    backgroundColor: AppColors.neutral200,
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppColors.primary600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${(progress * 100).toInt()}%',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    showingAllFallback
                                        ? 'All Developmental Milestones'
                                        : ageBand.displayName,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$completed of $total developmental goals achieved',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.neutral600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      MbChoiceChip(
                        label: 'All Domains',
                        selected: _selectedDomain == null,
                        onSelected: (_) =>
                            setState(() => _selectedDomain = null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ...MilestoneDomain.values.map((domain) {
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: MbChoiceChip(
                            label: domain.displayName,
                            selected: _selectedDomain == domain,
                            onSelected: (_) =>
                                setState(() => _selectedDomain = domain),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

              if (filteredList.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: MbEmptyState(
                      icon: Icons.checklist_rtl_rounded,
                      title: 'No Milestones Found',
                      message: 'No milestones recorded for this selection.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = filteredList[index];
                      return _MilestoneItemCard(
                        milestone: item,
                        onToggle: (bool? val) {
                          if (val != null) {
                            context.read<MilestonesCubit>().toggleMilestone(
                              milestoneId: item.id,
                              childId: effectiveChildId,
                              completed: val,
                            );
                          }
                        },
                      );
                    }, childCount: filteredList.length),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
            ],
          );
        },
      ),
    );
  }
}

class _MilestoneItemCard extends StatelessWidget {
  const _MilestoneItemCard({required this.milestone, required this.onToggle});

  final Milestone milestone;
  final ValueChanged<bool?> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDone = milestone.isCompleted;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: MbCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: isDone,
              activeColor: AppColors.primary600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: onToggle,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _domainColor(milestone.domain)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: Text(
                            milestone.domain.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _domainColor(milestone.domain),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        milestone.ageRangeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.neutral500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    milestone.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone
                          ? AppColors.neutral500
                          : AppColors.neutral900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    milestone.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                  if (isDone && milestone.completedAt != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Completed on ${milestone.completedAt!.toLocal().toString().split(' ')[0]}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (milestone.notes != null &&
                      milestone.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Note: ${milestone.notes!}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.neutral700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _domainColor(MilestoneDomain domain) {
    return switch (domain) {
      MilestoneDomain.physical => AppColors.primary600,
      MilestoneDomain.cognitive => AppColors.secondary600,
      MilestoneDomain.speech => AppColors.terracotta,
      MilestoneDomain.socialEmotional => AppColors.amber700,
    };
  }
}
