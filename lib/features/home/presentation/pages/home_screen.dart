import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/routes.dart';
import '../../../../core/domain/semantic_types.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ai_disclaimer_banner.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../../../children/presentation/cubit/milestones_cubit.dart';
import '../../../children/presentation/cubit/progress_timeline_cubit.dart';
import '../../../calendar/presentation/cubit/calendar_cubit.dart';
import '../../../calendar/presentation/cubit/calendar_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MilestonesCubit>()),
        BlocProvider(create: (_) => sl<ProgressTimelineCubit>()),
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
      context.read<MilestonesCubit>().load(activeChild.id);
      context.read<ProgressTimelineCubit>().load(activeChild.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChildrenCubit, ChildrenState>(
      listener: (context, state) => _syncChildData(state.activeChild),
      builder: (context, childrenState) {
        final activeChild = childrenState.activeChild;
        final authState = context.watch<AuthCubit>().state;
        final userName = authState.user?.firstName ?? 'Mama';

        // Trigger initial data load if needed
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

                  // // Greeting & Active Child Highlight Card
                  // if (activeChild != null)
                  //   MbCard(
                  //     onTap: () => ChildSwitcherSheet.show(context),
                  //     gradient: const LinearGradient(
                  //       colors: [Color(0xFFE8F5F3), Color(0xFFFDEEE6)],
                  //       begin: Alignment.topLeft,
                  //       end: Alignment.bottomRight,
                  //     ),
                  //     child: Row(
                  //       children: [
                  //         MbAvatar.fromName(
                  //           name: activeChild.name,
                  //           photoBytes: activeChild.photoBytes,
                  //           colorIndex: activeChild.avatarColorIndex,
                  //           radius: 27,
                  //         ),
                  //         const SizedBox(width: AppSpacing.md),
                  //         Expanded(
                  //           child: Column(
                  //             crossAxisAlignment: CrossAxisAlignment.start,
                  //             children: [
                  //               Row(
                  //                 children: [
                  //                   Flexible(
                  //                     child: Text(
                  //                       activeChild.name,
                  //                       style: AppTypography.h2.copyWith(fontSize: 20),
                  //                       overflow: TextOverflow.ellipsis,
                  //                     ),
                  //                   ),
                  //                   const SizedBox(width: AppSpacing.xs),
                  //                   const Icon(
                  //                     Icons.keyboard_arrow_down_rounded,
                  //                     color: AppColors.primary,
                  //                   ),
                  //                 ],
                  //               ),
                  //               const SizedBox(height: 2),
                  //               Text(
                  //                 '${activeChild.ageBand.displayName} • ${activeChild.sex.displayName}',
                  //                 style: AppTypography.caption.copyWith(
                  //                   color: AppColors.textSecondary,
                  //                   fontWeight: FontWeight.w600,
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //         Container(
                  //           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  //           decoration: BoxDecoration(
                  //             color: Colors.white,
                  //             borderRadius: BorderRadius.circular(AppRadii.pill),
                  //           ),
                  //           child: Row(
                  //             mainAxisSize: MainAxisSize.min,
                  //             children: [
                  //               const Icon(Icons.swap_horiz_rounded, size: 14, color: AppColors.primary),
                  //               const SizedBox(width: 4),
                  //               Text(
                  //                 'Switch',
                  //                 style: AppTypography.caption.copyWith(
                  //                   color: AppColors.primaryDark,
                  //                   fontWeight: FontWeight.w700,
                  //                 ),
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // const SizedBox(height: AppSpacing.lg),

                  // Welcome note
                  Text(
                    'Good day, $userName 👋',
                    style: AppTypography.h1,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Here is your child\'s developmental pulse today.',
                    style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Milestone Progress Card (Connected to MilestonesCubit)
                  if (activeChild != null)
                    BlocBuilder<MilestonesCubit, MilestonesState>(
                      builder: (context, milestoneState) {
                        final progress = milestoneState.progressForAgeBand(activeChild.ageBand);
                        final completed = milestoneState.completedForAgeBand(activeChild.ageBand);
                        final total = milestoneState.totalForAgeBand(activeChild.ageBand);

                        return MbCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          onTap: () => context.push('/children/${activeChild.id}/milestones'),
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
                                              const AlwaysStoppedAnimation(AppColors.primary600),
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
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Developmental Milestones',
                                          style: AppTypography.h3,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$completed of $total achieved for ${activeChild.ageBand.displayName}',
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

                  // Child Hub Quick Action Grid
                  if (activeChild != null) ...[
                    Row(
                      children: [
                        _QuickMetricButton(
                          icon: Icons.checklist_rounded,
                          label: 'Milestones',
                          color: AppColors.primary600,
                          onTap: () => context.push('/children/${activeChild.id}/milestones'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickMetricButton(
                          icon: Icons.menu_book_rounded,
                          label: 'Diary',
                          color: AppColors.secondary600,
                          onTap: () => context.push('/children/${activeChild.id}/observations'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickMetricButton(
                          icon: Icons.show_chart_rounded,
                          label: 'Timeline',
                          color: AppColors.terracotta,
                          onTap: () => context.push('/children/${activeChild.id}/progress'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _QuickMetricButton(
                          icon: Icons.person_outline_rounded,
                          label: 'Profile',
                          color: AppColors.amber700,
                          onTap: () => context.push('/children/${activeChild.id}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Quick Access: Specialists & Marketplace cards
                  Row(
                    children: [
                      Expanded(
                        child: MbCard(
                          color: AppColors.surface,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          onTap: () {
                            context.push(AppRoutes.specialists);
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: AppColors.calAppointmentBg,
                                  shape: BoxShape.circle,
                                  ),
                                child: const Icon(
                                  Icons.medical_services_rounded,
                                  color: AppColors.calAppointment,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text('Book Specialist', style: AppTypography.h3),
                              const SizedBox(height: 2),
                              Text(
                                'Speech, motor & behavioral',
                                style: AppTypography.caption,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              const VerifiedBadge(label: 'Verified Only'),
                            ],
                          ),
                        ),
                      ),
                      // const SizedBox(width: AppSpacing.md),
                      // Expanded(
                      //   child: MbCard(
                      //     color: AppColors.surface,
                      //     padding: const EdgeInsets.all(AppSpacing.md),
                      //     onTap: () => context.push(AppRoutes.marketplace),
                      //     child:  Column(
                      //       crossAxisAlignment: CrossAxisAlignment.start,
                      //       children: [
                      //         Container(
                      //           width: 40,
                      //           height: 40,
                      //           decoration: const BoxDecoration(
                      //             color: AppColors.secondaryContainer,
                      //             shape: BoxShape.circle,
                      //           ),
                      //           child: const Icon(
                      //             Icons.shopping_bag_rounded,
                      //             color: AppColors.secondaryDark,
                      //             size: 20,
                      //           ),
                      //         ),
                      //         const SizedBox(height: AppSpacing.md),
                      //         Text('Marketplace', style: AppTypography.h3),
                      //         const SizedBox(height: 2),
                      //         Text(
                      //           'Curated sensory & tools',
                      //           style: AppTypography.caption,
                      //         ),
                      //         const SizedBox(height: AppSpacing.sm),
                      //         const AdminApprovedBadge(),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Treatment Plans & Invoices Shortcut Card
                  MbCard(
                    color: AppColors.primary50,
                    onTap: () => context.push(AppRoutes.treatmentPlans),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.assignment_turned_in_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Treatment Plans & Invoices', style: AppTypography.h3),
                              Text(
                                'Review care schedules, approve plans & settle invoices',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: AppColors.primaryDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Activities Play Hub Shortcut Card
                  MbCard(
                    color: AppColors.secondaryContainer.withValues(alpha: 0.3),
                    onTap: () => context.go(AppRoutes.activities),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.secondary600,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.sports_esports_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Diagnostic Mini-Games', style: AppTypography.h3),
                              Text(
                                'Memory Match, Shape Sorter & Reaction Tap',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: AppColors.secondary700,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Design System Dev Gallery Banner
                  MbCard(
                    color: AppColors.tertiaryContainer.withValues(alpha: 0.5),
                    onTap: () => context.push(AppRoutes.devComponents),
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
                            Icons.palette_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Design System Gallery', style: AppTypography.h3),
                              Text(
                                'Inspect typography, color tokens, and components',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                          color: AppColors.tertiaryDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Today's Calendar Pulse preview
                  SectionHeader(
                    'Today\'s Agenda',
                    actionLabel: 'View Calendar',
                    onAction: () => context.go(AppRoutes.calendar),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  BlocBuilder<CalendarCubit, CalendarState>(
                    builder: (context, calState) {
                      final today = DateTime(2026, 11, 21);
                      final todayEvents = calState.events.where((e) {
                        final forChild = activeChild == null || e.childId == activeChild.id;
                        final sameDay = e.startTime.year == today.year &&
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
                                child: const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 20),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('No pending items today', style: AppTypography.label),
                                    Text(
                                      'All caught up for ${activeChild?.name ?? 'Child'}. Tap to plan upcoming events.',
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: todayEvents.take(2).map((evt) {
                          final color = switch (evt.type) {
                            CalendarEntryType.appointment => AppColors.calAppointment,
                            CalendarEntryType.aiTask => AppColors.calAiTask,
                            CalendarEntryType.game => AppColors.calGame,
                            CalendarEntryType.reminder => AppColors.calReminder,
                          };

                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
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
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        CalendarTypeBadge(evt.type),
                                        const SizedBox(height: 4),
                                        Text(
                                          evt.title,
                                          style: AppTypography.label.copyWith(
                                            decoration: evt.isCompleted ? TextDecoration.lineThrough : null,
                                            color: evt.isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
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
                                      evt.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                      color: evt.isCompleted ? AppColors.success : AppColors.outline,
                                      size: 24,
                                    ),
                                    onPressed: () {
                                      context.read<CalendarCubit>().toggleComplete(evt.id, evt.childId);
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
                  const SizedBox(height: AppSpacing.xl),

                  // AI Disclaimer Notice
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
