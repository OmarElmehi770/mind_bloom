import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../domain/entities/child.dart';
import '../../domain/entities/observation.dart';
import '../bloc/children_bloc.dart';
import '../bloc/observations_bloc.dart';
import '../bloc/observations_event.dart';
import '../bloc/observations_state.dart';

const _kObservationCategories = [
  'Behavioral',
  'Sensory',
  'Language',
  'Motor',
  'Sleep',
  'Nutrition',
  'Social',
];

class ObservationsDiaryScreen extends StatelessWidget {
  const ObservationsDiaryScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ObservationsBloc>()..add(ObservationsLoadRequested(childId)),
      child: _ObservationsView(childId: childId),
    );
  }
}

class _ObservationsView extends StatelessWidget {
  const _ObservationsView({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    final childrenState = context.watch<ChildrenBloc>().state;
    final child = childrenState.children.cast<Child?>().firstWhere(
          (c) => c?.id == childId,
          orElse: () => null,
        );

    final childName = child?.name ?? 'Child';

    return Scaffold(
      appBar: AppBar(
        title: Text('$childName\'s Diary'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary600,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_comment_rounded),
        label: const Text('Add Observation'),
        onPressed: () => _openObservationSheet(context),
      ),
      body: BlocConsumer<ObservationsBloc, ObservationsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ObservationsStatus.loading && state.observations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ObservationsStatus.failure && state.observations.isEmpty) {
            return Center(
              child: MbEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Unable to Load Diary',
                message: state.errorMessage ?? 'Please check your connection.',
                actionLabel: 'Retry',
                onAction: () =>
                    context.read<ObservationsBloc>().add(ObservationsLoadRequested(childId)),
              ),
            );
          }

          final observations = state.filteredObservations;

          return CustomScrollView(
            slivers: [
              // Category Filter Bar
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      MbChoiceChip(
                        label: 'All',
                        selected: state.selectedCategory == 'All',
                        onSelected: (_) => context
                            .read<ObservationsBloc>()
                            .add(const ObservationsCategoryFiltered('All')),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ..._kObservationCategories.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: MbChoiceChip(
                            label: cat,
                            selected: state.selectedCategory == cat,
                            onSelected: (_) => context
                                .read<ObservationsBloc>()
                                .add(ObservationsCategoryFiltered(cat)),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              if (observations.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: MbEmptyState(
                      icon: Icons.menu_book_rounded,
                      title: 'No Observations Yet',
                      message: 'Record sleep, mood, sensory reactions, or milestones to share with specialists.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = observations[index];
                        return _ObservationCard(
                          observation: item,
                          onEdit: () => _openObservationSheet(context, existing: item),
                          onDelete: () => _confirmDelete(context, item),
                        );
                      },
                      childCount: observations.length,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          );
        },
      ),
    );
  }

  void _openObservationSheet(BuildContext context, {Observation? existing}) {
    final noteController = TextEditingController(text: existing?.note ?? '');
    String selectedCat = existing?.category ?? _kObservationCategories.first;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                top: AppSpacing.lg,
                bottom: bottomInset + AppSpacing.lg,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          existing == null ? 'New Observation' : 'Edit Observation',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Category',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.neutral700,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: _kObservationCategories.map((cat) {
                        return MbChoiceChip(
                          label: cat,
                          selected: selectedCat == cat,
                          onSelected: (_) => setSheetState(() => selectedCat = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    MbTextField(
                      controller: noteController,
                      label: 'Observation Note',
                      hintText: 'What did you notice? (e.g. Sensitive to loud blender noise...)',
                      maxLines: 4,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    MbButton.primary(
                      label: existing == null ? 'Save Observation' : 'Update Observation',
                      onPressed: () {
                        final note = noteController.text.trim();
                        if (note.isEmpty) return;

                        final bloc = context.read<ObservationsBloc>();
                        if (existing == null) {
                          bloc.add(ObservationAdded(
                            childId: childId,
                            category: selectedCat,
                            note: note,
                          ));
                        } else {
                          bloc.add(ObservationUpdated(
                            existing.copyWith(category: selectedCat, note: note),
                          ));
                        }
                        Navigator.of(sheetCtx).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, Observation observation) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('Delete Observation?'),
          content: const Text('This entry will be permanently removed from the diary.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error500),
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                context.read<ObservationsBloc>().add(ObservationDeleted(observation.id));
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class _ObservationCard extends StatelessWidget {
  const _ObservationCard({
    required this.observation,
    required this.onEdit,
    required this.onDelete,
  });

  final Observation observation;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = observation.timestamp.toLocal().toString().split('.')[0];

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: MbCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary100,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    observation.category,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.primary700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    dateStr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.neutral500,
                    ),
                  ),
                ),
                if (!AppConfig.useRealBackend)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.neutral500),
                    onSelected: (val) {
                      if (val == 'edit') onEdit();
                      if (val == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: AppColors.error500),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: AppColors.error500)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              observation.note,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.neutral800,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
