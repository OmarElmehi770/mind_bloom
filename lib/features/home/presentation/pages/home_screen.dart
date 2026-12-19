import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_types.dart';
import '../../../../core/widgets/ai_disclaimer_banner.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../calendar/domain/entities/calendar_event.dart';
import '../../../calendar/presentation/cubit/calendar_cubit.dart';
import '../../../calendar/presentation/cubit/calendar_state.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/domain/entities/milestone.dart';
import '../../../children/domain/entities/observation.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../../../children/presentation/cubit/children_state.dart';
import '../../../children/presentation/cubit/milestones_cubit.dart';
import '../../../children/presentation/cubit/milestones_state.dart';
import '../../../children/presentation/cubit/observations_cubit.dart';
import '../../../children/presentation/cubit/observations_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MilestonesCubit>()),
        BlocProvider(create: (_) => sl<ObservationsCubit>()),
      ],
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  String? _lastLoadedChildId;

  void _syncChildData(Child? activeChild) {
    if (activeChild == null) return;
    if (activeChild.id != _lastLoadedChildId) {
      _lastLoadedChildId = activeChild.id;
      context.read<MilestonesCubit>().loadMilestones(activeChild.id);
      context.read<ObservationsCubit>().loadObservations(activeChild.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChildrenCubit, ChildrenState>(
      listener: (context, state) =>
          _syncChildData(state is ChildrenSuccess ? state.activeChild : null),
      builder: (context, childrenState) {
        final activeChild = childrenState is ChildrenSuccess
            ? childrenState.activeChild
            : null;
        final authState = context.watch<AuthCubit>().state;
        final userName = authState is AuthSuccess
            ? authState.user.firstName
            : 'Mama';

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _syncChildData(activeChild);
        });

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.md),

                  Text('Good day, $userName 👋', style: AppTypography.h1),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Here is your child\'s developmental pulse today.',
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (activeChild != null)
                    BlocBuilder<MilestonesCubit, MilestonesState>(
                      builder: (context, milestoneState) {
                        final allMilestones =
                            milestoneState is MilestonesSuccess
                            ? milestoneState.milestones
                            : const <Milestone>[];
                        final ageBandMilestones =
                            milestoneState is MilestonesSuccess
                            ? milestoneState.forAgeBand(activeChild.ageBand)
                            : const <Milestone>[];
                        final showingAllFallback =
                            ageBandMilestones.isEmpty &&
                            allMilestones.isNotEmpty;
                        final activeMilestones = showingAllFallback
                            ? allMilestones
                            : ageBandMilestones;
                        final total = activeMilestones.length;
                        final completed = activeMilestones
                            .where((m) => m.isCompleted)
                            .length;
                        final progress = total == 0 ? 0.0 : completed / total;

                        return MbCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          onTap: () => context.push(
                            '/children/${activeChild.id}/milestones',
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: CircularProgressIndicator(
                                          value: progress,
                                          strokeWidth: 5,
                                          backgroundColor: AppColors.neutral200,
                                          valueColor:
                                              const AlwaysStoppedAnimation(
                                                AppColors.primary600,
                                              ),
                                        ),
                                      ),
                                      Text(
                                        '${(progress * 100).toInt()}%',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: AppColors.primary800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Developmental Milestones',
                                          style: AppTypography.h3,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          showingAllFallback
                                              ? '$completed of $total developmental goals achieved'
                                              : '$completed of $total achieved for ${activeChild.ageBand.displayName}',
                                          style: AppTypography.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 14,
                                    color: AppColors.neutral400,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: AppSpacing.md),

                  if (activeChild != null) ...[
                    Row(
                      children: [
                        _QuickMetricButton(
                          icon: Icons.checklist_rounded,
                          label: 'Milestones',
                          color: AppColors.primary600,
                          onTap: () => context.push(
                            '/children/${activeChild.id}/milestones',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickMetricButton(
                          icon: Icons.menu_book_rounded,
                          label: 'Diary',
                          color: AppColors.secondary600,
                          onTap: () => context.push(
                            '/children/${activeChild.id}/observations',
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickMetricButton(
                          icon: Icons.person_outline_rounded,
                          label: 'Profile',
                          color: AppColors.amber700,
                          onTap: () =>
                              context.push('/children/${activeChild.id}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  SectionHeader(
                    'Today\'s Agenda',
                    actionLabel: 'View Calendar',
                    onAction: () => context.go(AppRoutes.calendar),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  BlocBuilder<CalendarCubit, CalendarState>(
                    builder: (context, calState) {
                      final allEvents = calState is CalendarSuccess
                          ? calState.events
                          : const <CalendarEvent>[];
                      final today = DateTime.now();
                      final todayEvents = allEvents.where((e) {
                        final forChild =
                            activeChild == null || e.childId == activeChild.id;
                        final sameDay =
                            e.startTime.year == today.year &&
                            e.startTime.month == today.month &&
                            e.startTime.day == today.day;
                        return forChild && sameDay;
                      }).toList();

                      if (todayEvents.isEmpty) {
                        return MbCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          onTap: () => context.go(AppRoutes.calendar),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.event_available_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'No pending items today',
                                      style: AppTypography.label,
                                    ),
                                    Text(
                                      'All caught up for ${activeChild?.name ?? 'Child'}. Tap to plan upcoming events.',
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: todayEvents.take(2).map((evt) {
                          final color = switch (evt.type) {
                            CalendarEntryType.appointment =>
                              AppColors.calAppointment,
                            CalendarEntryType.aiTask => AppColors.calAiTask,
                            CalendarEntryType.game => AppColors.calGame,
                            CalendarEntryType.reminder => AppColors.calReminder,
                          };

                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            child: MbCard(
                              onTap: () => context.go(AppRoutes.calendar),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CalendarTypeBadge(evt.type),
                                        const SizedBox(height: 4),
                                        Text(
                                          evt.title,
                                          style: AppTypography.label.copyWith(
                                            decoration: evt.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: evt.isCompleted
                                                ? AppColors.textSecondary
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${evt.childName} • ${evt.locationOrMode ?? 'Scheduled'}',
                                          style: AppTypography.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      evt.isCompleted
                                          ? Icons.check_circle_rounded
                                          : Icons
                                                .radio_button_unchecked_rounded,
                                      color: evt.isCompleted
                                          ? AppColors.success
                                          : AppColors.outline,
                                      size: 24,
                                    ),
                                    onPressed: () {
                                      context
                                          .read<CalendarCubit>()
                                          .toggleComplete(evt.id, evt.childId);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (activeChild != null) ...[
                    SectionHeader(
                      'Recent Observations',
                      actionLabel: 'View Diary',
                      onAction: () => context.push(
                        '/children/${activeChild.id}/observations',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    BlocBuilder<ObservationsCubit, ObservationsState>(
                      builder: (context, obsState) {
                        final allObservations = obsState is ObservationsSuccess
                            ? obsState.observations
                            : const <Observation>[];
                        final recent = allObservations.take(2).toList();
                        if (recent.isEmpty) {
                          return MbCard(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            onTap: () => context.push(
                              '/children/${activeChild.id}/observations',
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary600.withValues(
                                      alpha: 0.12,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.menu_book_rounded,
                                    color: AppColors.secondary600,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Start ${activeChild.name}\'s Diary',
                                        style: AppTypography.label,
                                      ),
                                      Text(
                                        'Tap to record sleep, speech, or sensory notes.',
                                        style: AppTypography.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: recent.map((obs) {
                            final dateLabel = obs.timestamp
                                .toLocal()
                                .toString()
                                .split(' ')
                                .first;
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: MbCard(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                onTap: () => context.push(
                                  '/children/${activeChild.id}/observations',
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary100,
                                            borderRadius: BorderRadius.circular(
                                              AppRadius.xs,
                                            ),
                                          ),
                                          child: Text(
                                            obs.category,
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: AppColors.primary700,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            dateLabel,
                                            style: AppTypography.caption
                                                .copyWith(
                                                  color: AppColors.neutral500,
                                                ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      obs.note,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.neutral800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  MbCard(
                    color: AppColors.tertiaryContainer.withValues(alpha: 0.45),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    onTap: () => context.go(AppRoutes.aiAssistant),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.tertiary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ask Bloom AI', style: AppTypography.h3),
                              Text(
                                'Ask about milestones, routines, or behaviors anytime',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.tertiaryDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  const AiDisclaimerBanner(compact: true),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickMetricButton extends StatelessWidget {
  const _QuickMetricButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.card),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.card),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.neutral200),
              borderRadius: BorderRadius.circular(AppRadii.card),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.neutral700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
