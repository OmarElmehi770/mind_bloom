import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../domain/entities/child.dart';
import '../../domain/entities/timeline_event.dart';
import '../cubit/children_cubit.dart';
import '../cubit/progress_timeline_cubit.dart';

class ProgressTimelineScreen extends StatelessWidget {
  const ProgressTimelineScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProgressTimelineCubit>()..load(childId),
      child: _ProgressTimelineView(childId: childId),
    );
  }
}

class _ProgressTimelineView extends StatelessWidget {
  const _ProgressTimelineView({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context) {
    final childrenState = context.watch<ChildrenCubit>().state;
    final child = childrenState.children.cast<Child?>().firstWhere(
          (c) => c?.id == childId,
          orElse: () => null,
        );

    final childName = child?.name ?? 'Child';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('$childName\'s Progress'),
      ),
      body: BlocConsumer<ProgressTimelineCubit, ProgressTimelineState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ProgressStatus.loading && state.events.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ProgressStatus.failure && state.events.isEmpty) {
            return Center(
              child: MbEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Unable to Load Timeline',
                message: state.errorMessage ?? 'Please check your connection.',
                actionLabel: 'Retry',
                onAction: () => context.read<ProgressTimelineCubit>().load(childId),
              ),
            );
          }

          final spots = state.chartSpots;
          final events = state.filteredEvents;

          return CustomScrollView(
            slivers: [
              // Trend Line Chart Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: MbCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.insights_rounded, color: AppColors.primary600, size: 20),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              'Developmental Trend',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Performance scores across games and questionnaires',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.neutral600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SizedBox(
                          height: 180,
                          child: spots.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Play games or complete questionnaires to see trend charts.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: AppColors.neutral500),
                                  ),
                                )
                              : LineChart(
                                  LineChartData(
                                    minY: 0,
                                    maxY: 105,
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (value) => const FlLine(
                                        color: AppColors.neutral200,
                                        strokeWidth: 1,
                                      ),
                                    ),
                                    titlesData: FlTitlesData(
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 30,
                                          interval: 25,
                                          getTitlesWidget: (val, meta) => Text(
                                            '${val.toInt()}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.neutral500,
                                            ),
                                          ),
                                        ),
                                      ),
                                      bottomTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                      topTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                      rightTitles: const AxisTitles(
                                        sideTitles: SideTitles(showTitles: false),
                                      ),
                                    ),
                                    borderData: FlBorderData(show: false),
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: spots,
                                        isCurved: true,
                                        color: AppColors.primary600,
                                        barWidth: 3,
                                        dotData: FlDotData(
                                          show: true,
                                          getDotPainter: (spot, percent, barData, index) =>
                                              FlDotCirclePainter(
                                            radius: 4,
                                            color: AppColors.primary700,
                                            strokeColor: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          color: AppColors.primary100.withValues(alpha: 0.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Filter Chips
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    children: [
                      MbChoiceChip(
                        label: 'All Events',
                        selected: state.selectedType == null,
                        onSelected: (_) => context.read<ProgressTimelineCubit>().filterType(null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ...TimelineEventType.values.map((type) {
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: MbChoiceChip(
                            label: type.displayName,
                            selected: state.selectedType == type,
                            onSelected: (_) =>
                                context.read<ProgressTimelineCubit>().filterType(type),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),

              // Event List
              if (events.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: MbEmptyState(
                      icon: Icons.timeline_rounded,
                      title: 'No Events Found',
                      message: 'No events logged for this category.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final event = events[index];
                        return _TimelineEventCard(event: event);
                      },
                      childCount: events.length,
                    ),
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

class _TimelineEventCard extends StatelessWidget {
  const _TimelineEventCard({required this.event});

  final TimelineEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = event.timestamp.toLocal().toString().split(' ')[0];

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: MbCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs + 2),
              decoration: BoxDecoration(
                color: _typeColor(event.type).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(_typeIcon(event.type), size: 20, color: _typeColor(event.type)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: _typeColor(event.type).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          event.type.displayName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _typeColor(event.type),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        dateStr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.neutral500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    event.title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.description,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral600),
                  ),
                  if (event.score != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary100,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        'Score: ${event.score}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primary800,
                          fontWeight: FontWeight.bold,
                        ),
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

  Color _typeColor(TimelineEventType type) {
    return switch (type) {
      TimelineEventType.milestone => AppColors.primary600,
      TimelineEventType.game => AppColors.secondary600,
      TimelineEventType.assessment => AppColors.terracotta,
      TimelineEventType.activity => AppColors.amber700,
    };
  }

  IconData _typeIcon(TimelineEventType type) {
    return switch (type) {
      TimelineEventType.milestone => Icons.check_circle_outline_rounded,
      TimelineEventType.game => Icons.sports_esports_outlined,
      TimelineEventType.assessment => Icons.assignment_outlined,
      TimelineEventType.activity => Icons.task_alt_outlined,
    };
  }
}
