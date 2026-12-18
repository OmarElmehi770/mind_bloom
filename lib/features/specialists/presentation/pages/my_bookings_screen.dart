import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../../core/widgets/mb_choice_chip.dart';
import '../../../../core/widgets/mb_states.dart';
import '../../../../core/widgets/mb_text_field.dart';
import '../../../telehealth/services/jitsi_telehealth_service.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/specialist.dart';
import '../cubit/my_bookings_cubit.dart';
import '../cubit/my_bookings_state.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MyBookingsCubit>().loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.treatmentPlans),
            icon: const Icon(Icons.assignment_outlined, size: 18),
            label: const Text('Plans'),
          ),
        ],
      ),
      body: BlocConsumer<MyBookingsCubit, MyBookingsState>(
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
          if (state.status == MyBookingsStatus.loading &&
              state.bookings.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state.status == MyBookingsStatus.failure &&
              state.bookings.isEmpty) {
            return Center(
              child: ErrorView(
                message: state.errorMessage ?? 'Failed to load bookings',
                onRetry: () =>
                    context.read<MyBookingsCubit>().loadBookings(),
              ),
            );
          }

          final filtered = state.filteredBookings;

          return Column(
            children: [
              _buildFilterTabBar(context, state),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<MyBookingsCubit>().loadBookings(),
                  child: filtered.isEmpty
                      ? const Center(
                          child: EmptyState(
                            icon: Icons.calendar_today_rounded,
                            title: 'No Bookings in this Category',
                            message:
                                'Book a consultation with a certified child specialist to see it here.',
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final booking = filtered[index];
                            log(booking.toString());
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.md),
                              child: _BookingCard(
                                booking: booking,
                                isLoading:
                                    state.actionBookingId == booking.id,
                                onCancel: () =>
                                    _showCancelDialog(context, booking),
                                onReview: () =>
                                    _showReviewDialog(context, booking),
                                onViewNotes: () =>
                                    _showNotesDialog(context, booking),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterTabBar(BuildContext context, MyBookingsState state) {
    final tabs = [
      {'key': 'all', 'label': 'All'},
      {'key': 'upcoming', 'label': 'Upcoming'},
      {'key': 'pendingReschedule', 'label': 'Reschedule'},
      {'key': 'completed', 'label': 'Completed'},
      {'key': 'cancelled', 'label': 'Cancelled'},
    ];

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((tab) {
            final isSelected = state.filterTab == tab['key'];
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: MbChoiceChip(
                label: tab['label']!,
                selected: isSelected,
                onSelected: (_) => context
                    .read<MyBookingsCubit>()
                    .setFilterTab(tab['key']!),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, Booking booking) {
    final reasonController = TextEditingController();
    final hoursDiff = booking.dateTime.difference(DateTime.now()).inHours;
    final isFullRefund = hoursDiff >= 24;
    final refundAmount =
        isFullRefund ? booking.feeEgp : (booking.feeEgp * 0.5).round();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Consultation?', style: AppTypography.h3),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to cancel your session with ${booking.specialistName} for ${booking.childName}?',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isFullRefund
                      ? AppColors.successContainer.withValues(alpha: 0.5)
                      : AppColors.warningContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: isFullRefund
                        ? AppColors.success
                        : AppColors.warning.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isFullRefund
                              ? Icons.check_circle_outline_rounded
                              : Icons.info_outline_rounded,
                          size: 18,
                          color: isFullRefund
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isFullRefund
                                ? '100% Full Refund Policy (>24h notice)'
                                : '50% Refund Policy (<24h notice)',
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isFullRefund
                                  ? AppColors.success
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Refund of $refundAmount EGP will be returned to your ${booking.paymentMethod}.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              MbTextField(
                controller: reasonController,
                label: 'Cancellation Reason',
                hint: 'e.g. Schedule conflict, child sick',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep Booking'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final reason = reasonController.text.trim().isNotEmpty
                  ? reasonController.text.trim()
                  : 'Cancelled by mother';
              final messenger = ScaffoldMessenger.of(context);
              final cubit = context.read<MyBookingsCubit>();
              Navigator.of(ctx).pop();
              final ok = await cubit.cancelBooking(
                bookingId: booking.id,
                reason: reason,
              );
              if (ok) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                        'Booking cancelled. $refundAmount EGP refunded to ${booking.paymentMethod}.'),
                    backgroundColor: AppColors.textPrimary,
                  ),
                );
              }
            },
            child: const Text('Confirm Cancellation'),
          ),
        ],
      ),
    );
  }

  void _showReviewDialog(BuildContext context, Booking booking) {
    double selectedRating = 5.0;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return AlertDialog(
            title: Text('Review ${booking.specialistName}',
                style: AppTypography.h3),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'How was your consultation experience for ${booking.childName}?',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starVal = index + 1.0;
                        return IconButton(
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            starVal <= selectedRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: const Color(0xFFF59E0B),
                            size: 32,
                          ),
                          onPressed: () {
                            setDialogState(() {
                              selectedRating = starVal;
                            });
                          },
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MbTextField(
                    controller: commentController,
                    label: 'Your Feedback',
                    hint: 'Share how helpful this session was...',
                    maxLines: 3,
                  ),
                ],
              ),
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
                  final comment = commentController.text.trim().isNotEmpty
                      ? commentController.text.trim()
                      : 'Great specialist session!';
                  final messenger = ScaffoldMessenger.of(context);
                  final cubit = context.read<MyBookingsCubit>();
                  Navigator.of(ctx).pop();
                  final ok = await cubit.submitReview(
                    bookingId: booking.id,
                    specialistId: booking.specialistId,
                    rating: selectedRating,
                    comment: comment,
                    authorName: 'Mother',
                  );
                  if (ok) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Thank you! Review submitted.'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                },
                child: const Text('Submit Review'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showNotesDialog(BuildContext context, Booking booking) {
    final note = booking.completionNote?.trim() ?? '';
    final hasNote = note.isNotEmpty;
    final isRtl = hasNote && RegExp(r'[\u0600-\u06FF]').hasMatch(note);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        title: const Text('Session Notes'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${booking.specialistName} • ${booking.childName}',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Directionality(
                  textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Text(
                    hasNote
                        ? note
                        : 'No session notes have been added for this consultation yet.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: hasNote
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.isLoading,
    required this.onCancel,
    required this.onReview,
    required this.onViewNotes,
  });

  final Booking booking;
  final bool isLoading;
  final VoidCallback onCancel;
  final VoidCallback onReview;
  final VoidCallback onViewNotes;

  @override
  Widget build(BuildContext context) {
    Color fgColor = AppColors.primaryDark;
    Color bgColor = AppColors.primaryContainer;
    switch (booking.status) {
      case BookingStatus.pending:
        fgColor = AppColors.warning;
        bgColor = AppColors.warningContainer;
      case BookingStatus.confirmed:
        fgColor = AppColors.primaryDark;
        bgColor = AppColors.primaryContainer;
      case BookingStatus.pendingReschedule:
        fgColor = AppColors.secondaryDark;
        bgColor = AppColors.warningContainer;
      case BookingStatus.completed:
        fgColor = AppColors.success;
        bgColor = AppColors.successContainer;
      case BookingStatus.cancelled:
        fgColor = AppColors.textSecondary;
        bgColor = AppColors.surfaceMuted;
      case BookingStatus.rejected:
      case BookingStatus.noShow:
        fgColor = AppColors.error;
        bgColor = AppColors.errorContainer;
    }

    final dt = booking.dateTime;
    final startStr = SpecialistSlot.formatTime12h(dt);
    final endStr = SpecialistSlot.formatTime12h(
      dt.add(Duration(minutes: booking.durationMinutes)),
    );
    final dateStr =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} • $startStr – $endStr';

    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MbAvatar.fromName(name: booking.specialistName, radius: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.specialistName,
                      style: AppTypography.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      booking.specialistTitle,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    MbBadge(
                      label: booking.status.displayName,
                      foreground: fgColor,
                      background: bgColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.child_care_rounded,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              booking.childName,
                              style: AppTypography.caption
                                  .copyWith(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          booking.isTelehealth
                              ? Icons.videocam_rounded
                              : Icons.apartment_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          booking.isTelehealth ? 'Telehealth' : 'Clinic',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(dateStr, style: AppTypography.caption),
                      ],
                    ),
                    Text(
                      '${booking.feeEgp} EGP • ${booking.paymentStatus.displayName}',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (booking.isPendingReschedule &&
              booking.proposedNewTime != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.warningContainer,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      size: 16, color: AppColors.warning),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Specialist proposed new time: ${_formatDt(booking.proposedNewTime!)}',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (booking.isCancelled && booking.refundAmountEgp != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Cancelled: ${booking.cancellationReason ?? 'No reason provided'} • Refunded ${booking.refundAmountEgp} EGP',
              style: AppTypography.caption.copyWith(
                color: AppColors.error,
                fontStyle: FontStyle.italic,
              ),
            ),
          ] else if (booking.isCancelled && booking.cancellationReason != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Cancelled: ${booking.cancellationReason}',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (booking.isRejected && booking.rejectionReason != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Declined: ${booking.rejectionReason}',
              style: AppTypography.caption.copyWith(
                color: AppColors.error,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          if (booking.review != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 4),
                  Text('${booking.review!.rating.toStringAsFixed(1)} ★',
                      style: AppTypography.caption
                          .copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '"${booking.review!.comment}"',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (booking.canCancel)
                  TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    child: const Text('Cancel Session',
                        style: TextStyle(fontSize: 12)),
                  ),
                if (booking.isUpcoming && booking.isTelehealth)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () =>
                        JitsiTelehealthService.resolve().joinBooking(
                      context,
                      booking: booking,
                    ),
                    icon: const Icon(Icons.videocam_rounded, size: 16),
                    label: const Text('Join Telehealth',
                        style: TextStyle(fontSize: 12)),
                  ),
                if (booking.isCompleted) ...[
                  if (booking.review == null)
                    // OutlinedButton.icon(
                    //   onPressed: onReview,
                    //   icon: const Icon(Icons.rate_review_outlined, size: 14),
                    //   label: const Text('Leave Review',
                    //       style: TextStyle(fontSize: 12)),
                    // ),
                  OutlinedButton.icon(
                    onPressed: onViewNotes,
                    icon: const Icon(Icons.notes_rounded, size: 14),
                    label: const Text('View Notes',
                        style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      minimumSize: Size.zero,
                    ),
                    onPressed: () => context
                        .push('/specialists/${booking.specialistId}/book/slots'),
                    child: const Text('Book Again',
                        style: TextStyle(fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDt(DateTime dt) {
    return '${dt.month}/${dt.day} • ${SpecialistSlot.formatTime12h(dt)}';
  }
}
