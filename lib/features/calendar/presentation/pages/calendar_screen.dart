import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../app/router/routes.dart';

import '../../../../core/domain/semantic_types.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../../children/presentation/cubit/children_cubit.dart';
import '../../../specialists/domain/entities/booking.dart';
import '../../../telehealth/services/jitsi_telehealth_service.dart';
import '../../domain/entities/calendar_event.dart';
import '../cubit/calendar_cubit.dart';
import '../cubit/calendar_state.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CalendarCubit>();
    if (cubit.state.status == CalendarStatus.initial) {
      cubit.loadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CalendarCubit, CalendarState>(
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
        final cubit = context.read<CalendarCubit>();
        final childrenState = context.watch<ChildrenCubit>().state;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            title: Text('Unified Calendar', style: AppTypography.h2),
            actions: [
              IconButton(
                tooltip: state.calendarFormat == CalendarFormat.month
                    ? 'Switch to Week View'
                    : 'Switch to Month View',
                icon: Icon(
                  state.calendarFormat == CalendarFormat.month
                      ? Icons.calendar_view_week_rounded
                      : Icons.calendar_month_rounded,
                  color: AppColors.primary,
                ),
                onPressed: () {
                  final nextFormat = state.calendarFormat == CalendarFormat.month
                      ? CalendarFormat.week
                      : CalendarFormat.month;
                  cubit.onFormatChanged(nextFormat);
                },
              ),
              IconButton(
                tooltip: 'Refresh Calendar',
                icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
                onPressed: cubit.loadEvents,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'calendar_add_reminder_fab',
            onPressed: () => _showAddReminderSheet(context, cubit, childrenState),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: Text('Add Reminder', style: AppTypography.button),
          ),
          body: RefreshIndicator(
            onRefresh: cubit.loadEvents,
            color: AppColors.primary,
            child: CustomScrollView(
              slivers: [
                // Child filter pills carousel
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All Children'),
                            selected: state.selectedChildId == null,
                            selectedColor: AppColors.primaryContainer,
                            backgroundColor: AppColors.surface,
                            labelStyle: AppTypography.caption.copyWith(
                              color: state.selectedChildId == null ? AppColors.primaryDark : AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => cubit.onChildFilterChanged(null),
                          ),
                          for (final child in childrenState.children) ...[
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: Text(child.name),
                              selected: state.selectedChildId == child.id,
                              selectedColor: AppColors.primaryContainer,
                              backgroundColor: AppColors.surface,
                              labelStyle: AppTypography.caption.copyWith(
                                color: state.selectedChildId == child.id
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                              onSelected: (_) => cubit.onChildFilterChanged(child.id),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // TableCalendar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                    child: MbCard(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      child: TableCalendar<CalendarEvent>(
                        firstDay: DateTime.utc(2025, 1, 1),
                        lastDay: DateTime.utc(2028, 12, 31),
                        focusedDay: state.focusedDay,
                        selectedDayPredicate: (day) => isSameDay(state.selectedDay, day),
                        calendarFormat: state.calendarFormat,
                        availableCalendarFormats: const {
                          CalendarFormat.month: 'Month',
                          CalendarFormat.week: 'Week',
                        },
                        eventLoader: (day) => state.eventsForDay(day),
                        startingDayOfWeek: StartingDayOfWeek.saturday,
                        headerStyle: HeaderStyle(
                          titleCentered: true,
                          formatButtonVisible: false,
                          titleTextStyle: AppTypography.h3,
                          leftChevronIcon: const Icon(Icons.chevron_left_rounded, color: AppColors.textPrimary),
                          rightChevronIcon: const Icon(Icons.chevron_right_rounded, color: AppColors.textPrimary),
                        ),
                        calendarStyle: CalendarStyle(
                          todayDecoration: BoxDecoration(
                            color: AppColors.primaryContainer.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          todayTextStyle: AppTypography.bodyMedium.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                          selectedDecoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          selectedTextStyle: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          weekendTextStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                          defaultTextStyle: AppTypography.bodyMedium,
                        ),
                        calendarBuilders: CalendarBuilders(
                          markerBuilder: (context, day, events) {
                            if (events.isEmpty) return null;
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: events.take(4).map((event) {
                                final color = switch (event.type) {
                                  CalendarEntryType.appointment => AppColors.calAppointment,
                                  CalendarEntryType.aiTask => AppColors.calAiTask,
                                  CalendarEntryType.game => AppColors.calGame,
                                  CalendarEntryType.reminder => AppColors.calReminder,
                                };
                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                        onDaySelected: (selectedDay, focusedDay) {
                          cubit.onDaySelected(selectedDay, focusedDay);
                        },
                        onPageChanged: (focusedDay) {
                          cubit.onPageChanged(focusedDay);
                        },
                      ),
                    ),
                  ),
                ),

                // Selected Day Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                    child: Row(
                      children: [
                        Text(
                          DateFormat('EEEE, MMM d, y').format(state.selectedDay),
                          style: AppTypography.h3,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            '${state.selectedDayEvents.length} items',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Selected Day Events List
                if (state.status == CalendarStatus.loading && state.events.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  )
                else if (state.selectedDayEvents.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg),
                      child: EmptyState(
                        icon: Icons.event_available_rounded,
                        title: 'No events scheduled',
                        message: 'Nothing scheduled for this day. Tap below to create a personal reminder.',
                        color: AppColors.primary,
                        actionLabel: 'Add Reminder',
                        onAction: () => _showAddReminderSheet(context, cubit, childrenState),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final event = state.selectedDayEvents[index];
                          return _CalendarEventCard(
                            event: event,
                            onToggleComplete: () async {
                              final ok = await cubit.toggleComplete(event.id, event.childId);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      !event.isCompleted
                                          ? 'Event completed & logged to timeline!'
                                          : 'Event marked incomplete.',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            onSnooze: event.type == CalendarEntryType.aiTask
                                ? () => _showSnoozeSheet(context, cubit, event)
                                : null,
                            onDelete: () {
                              if (event.type == CalendarEntryType.reminder) {
                                _confirmDeleteReminder(context, cubit, event);
                              } else if (event.type == CalendarEntryType.appointment) {
                                _showAppointmentProtectionDialog(context, event);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${event.type.label} cannot be deleted from the calendar.'),
                                  ),
                                );
                              }
                            },
                            onApproveReschedule: event.isReschedulePending
                                ? () async {
                                    final ok = await cubit.approveReschedule(event.id);
                                    if (ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Reschedule approved! Calendar updated.'),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                    }
                                  }
                                : null,
                            onDeclineReschedule: event.isReschedulePending
                                ? () async {
                                    final ok = await cubit.declineReschedule(event.id);
                                    if (ok && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Reschedule declined. Kept original time.'),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                          );
                        },
                        childCount: state.selectedDayEvents.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAppointmentProtectionDialog(BuildContext context, CalendarEvent event) {
    final bookingId = event.id.startsWith('bk_') ? event.id.substring(3) : event.id;
    final meetingUrl = Booking.buildJitsiMeetingUrl(bookingId);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: const BoxDecoration(
                color: AppColors.calAppointmentBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.security_rounded,
                color: AppColors.calAppointment,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text(
                'Appointment Protection',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          'Specialist appointments cannot be deleted directly from the calendar. '
          'Please manage cancellations or modifications through the Specialist Booking Directory to ensure proper escrow refund processing and practitioner notice.',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            child: const Text('Manage in My Bookings'),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push(AppRoutes.myBookings);
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.calAppointment,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              JitsiTelehealthService.resolve().joinSession(
                context,
                bookingId: bookingId,
                meetingUrl: meetingUrl,
                specialistName: event.specialistName,
              );
            },
            child: const Text('Join Telehealth'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteReminder(BuildContext context, CalendarCubit cubit, CalendarEvent event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
        title: const Text('Delete Reminder?'),
        content: Text('Are you sure you want to remove "${event.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final ok = await cubit.deletePersonalReminder(event.id);
              if (ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reminder deleted.')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showSnoozeSheet(BuildContext context, CalendarCubit cubit, CalendarEvent event) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Snooze AI Task', style: AppTypography.h3),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Reschedule "${event.title}" to a later time without losing streak.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: const Icon(Icons.alarm_add_rounded, color: AppColors.calAiTask),
                title: const Text('+1 Hour'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  cubit.snoozeAiTask(event.id, const Duration(hours: 1));
                },
              ),
              ListTile(
                leading: const Icon(Icons.today_rounded, color: AppColors.calAiTask),
                title: const Text('+1 Day (Tomorrow same time)'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  cubit.snoozeAiTask(event.id, const Duration(days: 1));
                },
              ),
              ListTile(
                leading: const Icon(Icons.next_week_rounded, color: AppColors.calAiTask),
                title: const Text('+3 Days'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  cubit.snoozeAiTask(event.id, const Duration(days: 3));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddReminderSheet(BuildContext context, CalendarCubit cubit, ChildrenState childrenState) {
    if (childrenState.children.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please register a child first before creating reminders.')),
      );
      return;
    }

    final titleController = TextEditingController();
    final notesController = TextEditingController();
    var selectedChild = childrenState.activeChild ?? childrenState.children.first;
    var reminderDate = cubit.state.selectedDay;
    var reminderTime = const TimeOfDay(hour: 10, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Add Personal Reminder', style: AppTypography.h3),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Child selector
                  Text('Assign to Child', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    initialValue: selectedChild.id,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        borderSide: const BorderSide(color: AppColors.outline),
                      ),
                    ),
                    items: childrenState.children
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setSheetState(() {
                          selectedChild = childrenState.children.firstWhere((c) => c.id == val);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Title field
                  MbTextField(
                    controller: titleController,
                    label: 'Reminder Title',
                    hint: 'e.g. Give iron drops, Check speech workbook',
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Date and Time picker row
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today_rounded, size: 16),
                          label: Text(DateFormat('MMM d, y').format(reminderDate)),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: reminderDate,
                              firstDate: DateTime(2025, 1, 1),
                              lastDate: DateTime(2028, 12, 31),
                            );
                            if (picked != null) {
                              setSheetState(() => reminderDate = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time_rounded, size: 16),
                          label: Text(reminderTime.format(ctx)),
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: reminderTime,
                            );
                            if (picked != null) {
                              setSheetState(() => reminderTime = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Optional notes
                  MbTextField(
                    controller: notesController,
                    label: 'Notes / Location (Optional)',
                    hint: 'e.g. Kitchen medicine cabinet',
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    child: MbButton(
                      label: 'Save Reminder',
                      onPressed: () async {
                        final title = titleController.text.trim();
                        if (title.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter a reminder title.'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                          return;
                        }

                        final combinedStart = DateTime(
                          reminderDate.year,
                          reminderDate.month,
                          reminderDate.day,
                          reminderTime.hour,
                          reminderTime.minute,
                        );

                        Navigator.of(sheetContext).pop();
                        final ok = await cubit.createReminder(
                          NewCalendarReminder(
                            childId: selectedChild.id,
                            childName: selectedChild.name,
                            title: title,
                            description: notesController.text.trim(),
                            startTime: combinedStart,
                          ),
                        );

                        if (ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Reminder saved to calendar!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CalendarEventCard extends StatelessWidget {
  const _CalendarEventCard({
    required this.event,
    required this.onToggleComplete,
    this.onSnooze,
    required this.onDelete,
    this.onApproveReschedule,
    this.onDeclineReschedule,
  });

  final CalendarEvent event;
  final VoidCallback onToggleComplete;
  final VoidCallback? onSnooze;
  final VoidCallback onDelete;
  final VoidCallback? onApproveReschedule;
  final VoidCallback? onDeclineReschedule;

  @override
  Widget build(BuildContext context) {
    final color = switch (event.type) {
      CalendarEntryType.appointment => AppColors.calAppointment,
      CalendarEntryType.aiTask => AppColors.calAiTask,
      CalendarEntryType.game => AppColors.calGame,
      CalendarEntryType.reminder => AppColors.calReminder,
    };

    final timeFormatter = DateFormat('h:mm a');
    final timeRange = '${timeFormatter.format(event.startTime)} - ${timeFormatter.format(event.endTime)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pending Reschedule Banner (FR-19)
          if (event.isReschedulePending && event.proposedNewTime != null)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.warningContainer,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: AppColors.warning),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.schedule_send_rounded, color: AppColors.warning, size: 18),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Specialist Proposed Reschedule',
                          style: AppTypography.label.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Proposed new time: ${DateFormat('EEE, MMM d • h:mm a').format(event.proposedNewTime!)}',
                    style: AppTypography.caption.copyWith(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: onDeclineReschedule,
                        child: const Text('Decline', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ElevatedButton(
                        onPressed: onApproveReschedule,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.pill)),
                        ),
                        child: const Text('Approve'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          MbCard(
            color: AppColors.surface,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Color strip
                Container(
                  width: 4,
                  height: 54,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Main Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                CalendarTypeBadge(event.type),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(AppRadii.pill),
                                  ),
                                  child: Text(
                                    event.childName,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          if (onSnooze != null) ...[
                            IconButton(
                              icon: const Icon(Icons.snooze_rounded, size: 20, color: AppColors.calAiTask),
                              tooltip: 'Snooze task',
                              onPressed: onSnooze,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          IconButton(
                            icon: Icon(
                              event.type == CalendarEntryType.appointment
                                  ? Icons.info_outline_rounded
                                  : Icons.delete_outline_rounded,
                              size: 20,
                              color: event.type == CalendarEntryType.appointment
                                  ? AppColors.calAppointment
                                  : AppColors.textSecondary,
                            ),
                            tooltip: event.type == CalendarEntryType.appointment
                                ? 'Appointment policy'
                                : 'Delete reminder',
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        event.title,
                        style: AppTypography.label.copyWith(
                          fontSize: 15,
                          decoration: event.isCompleted ? TextDecoration.lineThrough : null,
                          color: event.isCompleted ? AppColors.textSecondary : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            timeRange,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                          if (event.specialistName != null) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Text('•', style: AppTypography.caption),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                event.specialistName!,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.calAppointment,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (event.locationOrMode != null && event.locationOrMode!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              event.locationOrMode!,
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                      if (event.description.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          event.description,
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: AppSpacing.sm),

                // Complete checkbox toggle
                IconButton(
                  tooltip: event.isCompleted ? 'Mark incomplete' : 'Mark completed',
                  icon: Icon(
                    event.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    color: event.isCompleted ? AppColors.success : AppColors.outline,
                    size: 26,
                  ),
                  onPressed: onToggleComplete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
