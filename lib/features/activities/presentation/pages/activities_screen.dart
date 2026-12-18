import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../cubit/activities_cubit.dart';

const _kArticleCategories = [
  'All',
  'Sensory & Focus',
  'Emotional Regulation',
  'Motor Skills',
  'Speech & Language',
];

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeChild = context.watch<ChildrenCubit>().state.activeChild;

    return BlocProvider.value(
      value: sl<ActivitiesCubit>(),
      child: _ActivitiesView(
        tabController: _tabController,
        activeChild: activeChild,
      ),
    );
  }
}

class _ActivitiesView extends StatefulWidget {
  const _ActivitiesView({
    required this.tabController,
    required this.activeChild,
  });

  final TabController tabController;
  final Child? activeChild;

  @override
  State<_ActivitiesView> createState() => _ActivitiesViewState();
}

class _ActivitiesViewState extends State<_ActivitiesView> {
  String? _lastLoadedChildId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkAndLoad();
  }

  @override
  void didUpdateWidget(covariant _ActivitiesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeChild?.id != widget.activeChild?.id) {
      _checkAndLoad();
    }
  }

  void _checkAndLoad() {
    final child = widget.activeChild;
    if (child != null && child.id != _lastLoadedChildId) {
      _lastLoadedChildId = child.id;
      context.read<ActivitiesCubit>().load(
            childId: child.id,
            childAgeBand: child.ageBand,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final childName = widget.activeChild?.name ?? 'Child';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activities Hub'),
        bottom: TabBar(
          controller: widget.tabController,
          indicatorColor: AppColors.primary600,
          labelColor: AppColors.primary700,
          unselectedLabelColor: AppColors.neutral600,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Explore'),
            Tab(text: 'Assess'),
            Tab(text: 'My Tasks'),
          ],
        ),
      ),
      body: BlocConsumer<ActivitiesCubit, ActivitiesState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ActivitiesStatus.loading && state.articles.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ActivitiesStatus.failure && state.articles.isEmpty) {
            return Center(
              child: EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Failed to Load Activities',
                message: state.errorMessage ?? 'Please check your connection.',
                actionLabel: 'Retry',
                onAction: () => _checkAndLoad(),
              ),
            );
          }

          return TabBarView(
            controller: widget.tabController,
            children: [
              _ExploreTab(childName: childName),
              _AssessTab(childName: childName),
              _MyActivitiesTab(
                childId: widget.activeChild?.id ?? '',
                childName: childName,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Tier 1: Explore Tab
// ----------------------------------------------------------------------
class _ExploreTab extends StatelessWidget {
  const _ExploreTab({required this.childName});
  final String childName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.watch<ActivitiesCubit>();
    final state = cubit.state;
    final articles = state.filteredArticles;

    return CustomScrollView(
      slivers: [
        // Category Filter Chips
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: _kArticleCategories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: MbChoiceChip(
                    label: cat,
                    selected: state.selectedArticleCategory == cat,
                    onSelected: (_) => cubit.filterCategory(cat),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        if (articles.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: EmptyState(
                icon: Icons.article_outlined,
                title: 'No Articles Found',
                message: 'No guides or videos match your selected category.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final article = articles[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: MbCard(
                      onTap: () => context.push('/activities/article/${article.id}'),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary100,
                                  borderRadius: BorderRadius.circular(AppRadius.xs),
                                ),
                                child: Text(
                                  article.category,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.primary700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              if (article.isVideo)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.terracotta.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(AppRadius.xs),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.play_circle_outline, size: 12, color: AppColors.terracotta),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Video',
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: AppColors.terracotta,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const Spacer(),
                              IconButton(
                                iconSize: 20,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  article.isBookmarked
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: article.isBookmarked ? AppColors.terracotta : AppColors.neutral400,
                                ),
                                onPressed: () => cubit.toggleBookmark(article.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            article.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            article.content,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.neutral600,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${article.readTimeMinutes} min ${article.isVideo ? 'video' : 'read'} • By ${article.author}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.neutral500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.neutral400),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: articles.length,
              ),
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}

// ----------------------------------------------------------------------
// Tier 2: Assess Tab (3 Mini Games + Questionnaire)
// ----------------------------------------------------------------------
class _AssessTab extends StatelessWidget {
  const _AssessTab({required this.childName});
  final String childName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner
          MbCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primary100,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(Icons.psychology_rounded, color: AppColors.primary700, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Interactive Play Assessments',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Age-calibrated mini-games that evaluate working memory, motor skills, and reaction speed.',
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text(
            'Mini-Games for $childName',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Game 1: Memory Match
          _GameCard(
            icon: Icons.grid_view_rounded,
            iconColor: AppColors.primary600,
            title: 'Memory Match',
            skills: 'Working Memory • Visual Association',
            duration: '2–3 mins',
            description: 'Flip and match colorful pairs of playful cards to evaluate retention.',
            onPlay: () => context.push('/activities/game/memory-match'),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Game 2: Shape Sorter
          _GameCard(
            icon: Icons.category_rounded,
            iconColor: AppColors.secondary600,
            title: 'Shape Sorter & Outline Match',
            skills: 'Fine Motor • Spatial Geometry',
            duration: '2 mins',
            description: 'Drag colorful geometric shapes into their outline silhouettes.',
            onPlay: () => context.push('/activities/game/shape-sorter'),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Game 3: Color Reaction Tap
          _GameCard(
            icon: Icons.flash_on_rounded,
            iconColor: AppColors.terracotta,
            title: 'Color Reaction Tap',
            skills: 'Inhibition Control • Motor Speed',
            duration: '1–2 mins',
            description: 'Tap the target color under pressure to test impulse response.',
            onPlay: () => context.push('/activities/game/color-reaction'),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Clinical Questionnaire (FR-10)
          Text(
            'Clinical Questionnaire',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.sm),
          _GameCard(
            icon: Icons.assignment_outlined,
            iconColor: AppColors.amber700,
            title: '5-Question Developmental Screen',
            skills: 'Communication • Joint Attention • Play',
            duration: '3 mins',
            description: 'Validated parent-report screening with instant Green/Orange/Red triage.',
            onPlay: () => context.push('/activities/questionnaire'),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.skills,
    required this.duration,
    required this.description,
    required this.onPlay,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String skills;
  final String duration;
  final String description;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MbCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                    Text(
                      skills,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.neutral100,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Text(
                  duration,
                  style: theme.textTheme.labelSmall?.copyWith(color: AppColors.neutral700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.neutral700),
          ),
          const SizedBox(height: AppSpacing.md),
          MbButton.primary(
            label: 'Start Activity',
            icon: Icons.play_arrow_rounded,
            onPressed: onPlay,
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// Tier 3: My Activities Tab (Assigned Tasks)
// ----------------------------------------------------------------------
class _MyActivitiesTab extends StatelessWidget {
  const _MyActivitiesTab({
    required this.childId,
    required this.childName,
  });

  final String childId;
  final String childName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.watch<ActivitiesCubit>();
    final tasks = cubit.state.tasks;

    if (tasks.isEmpty) {
      return Center(
        child: EmptyState(
          icon: Icons.task_alt_rounded,
          title: 'No Assigned Tasks',
          message: 'All recommended activities for $childName are up to date!',
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        final isDone = task.isCompleted;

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
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: task.isAiSuggested
                            ? AppColors.primary100
                            : AppColors.secondary100,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        task.source,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: task.isAiSuggested
                              ? AppColors.primary700
                              : AppColors.secondary700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Due: ${task.dueDate.toLocal().toString().split(' ')[0]}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isDone ? AppColors.neutral500 : AppColors.neutral700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  task.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    color: isDone ? AppColors.neutral500 : AppColors.neutral900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  task.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _TaskMetaPill(
                      icon: Icons.person_outline_rounded,
                      label: task.assignedBy,
                    ),
                    if (task.frequency != null && task.frequency!.isNotEmpty)
                      _TaskMetaPill(
                        icon: Icons.repeat_rounded,
                        label: task.frequency!,
                      ),
                    if (task.durationMinutes != null)
                      _TaskMetaPill(
                        icon: Icons.timer_outlined,
                        label: '${task.durationMinutes} min',
                      ),
                    if (task.isInProgress)
                      const _TaskMetaPill(
                        icon: Icons.autorenew_rounded,
                        label: 'In Progress',
                        highlightColor: AppColors.primary700,
                      ),
                    if (task.isRetracted)
                      const _TaskMetaPill(
                        icon: Icons.block_rounded,
                        label: 'Retracted',
                        highlightColor: AppColors.error,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    if (isDone)
                      Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.success600, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            'Completed',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.success600,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      )
                    else
                      MbButton.secondary(
                        label: task.isRetracted ? 'Retracted' : 'Mark as Completed',
                        icon: Icons.check_rounded,
                        expand: false,
                        onPressed: task.isRetracted
                            ? null
                            : () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final ok = await cubit.markTaskCompleted(task.id, childId);
                                if (ok) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Great job completing "${task.title}"!'),
                                    ),
                                  );
                                } else {
                                  final err = cubit.state.errorMessage;
                                  if (err != null) {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(err),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                }
                              },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskMetaPill extends StatelessWidget {
  const _TaskMetaPill({
    required this.icon,
    required this.label,
    this.highlightColor,
  });

  final IconData icon;
  final String label;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final fg = highlightColor ?? AppColors.neutral700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlightColor != null
            ? highlightColor!.withValues(alpha: 0.12)
            : AppColors.neutral100,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: highlightColor != null ? FontWeight.bold : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
