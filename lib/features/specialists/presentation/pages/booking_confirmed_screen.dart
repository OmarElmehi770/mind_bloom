import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/mb_avatar.dart';
import '../../../../core/widgets/mb_button.dart';
import '../../../../core/widgets/mb_card.dart';
import '../../../telehealth/services/jitsi_telehealth_service.dart';
import '../cubit/booking_flow_cubit.dart';
import '../cubit/booking_flow_state.dart';
import '../../domain/entities/booking.dart';

class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({
    required this.specialistId,
    super.key,
  });

  final String specialistId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BookingFlowCubit>().state;
    final booking = state.createdBooking;
    final spec = state.specialist;

    final bookingId = booking?.id ?? 'bk_demo';
    final isTelehealth = state.format == 'telehealth';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Confirmation'),
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.go(AppRoutes.home),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppColors.successContainer,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 48,
                    color: AppColors.success,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              booking?.status == BookingStatus.pending
                  ? 'Booking Requested!'
                  : 'Consultation Confirmed!',
              style: AppTypography.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              booking?.status == BookingStatus.pending
                  ? 'Your consultation request is pending specialist confirmation. Funds are held safely in escrow.'
                  : 'Your booking has been secured and funds held safely in escrow.',
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildCalendarSyncNotice(),
            const SizedBox(height: AppSpacing.lg),
            _buildBookingDetailsCard(state, spec, bookingId),
            const SizedBox(height: AppSpacing.xl),
            if (isTelehealth) ...[
              MbButton.primary(
                label: 'Join Telehealth Meeting',
                icon: Icons.videocam_rounded,
                onPressed: () {
                  final service = JitsiTelehealthService.resolve();
                  if (booking != null) {
                    service.joinBooking(context, booking: booking);
                  } else {
                    service.joinSession(
                      context,
                      bookingId: bookingId,
                      meetingUrl: Booking.buildJitsiMeetingUrl(bookingId),
                      specialistName: spec?.name,
                    );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            MbButton.secondary(
              label: 'View in Unified Calendar',
              icon: Icons.calendar_today_rounded,
              expand: true,
              onPressed: () => context.go(AppRoutes.calendar),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.button),
                ),
              ),
              onPressed: () => context.push(AppRoutes.myBookings),
              child: const Text('Go to My Bookings'),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarSyncNotice() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_available_rounded,
              color: AppColors.primary, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Synced to Unified Calendar',
                  style: AppTypography.label.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Added as a Blue Specialist Appointment with reminders.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingDetailsCard(
    BookingFlowState state,
    dynamic spec,
    String bookingId,
  ) {
    final slot = state.slot;
    final slotStr = slot != null
        ? '${slot.dateTime.year}-${slot.dateTime.month.toString().padLeft(2, '0')}-${slot.dateTime.day.toString().padLeft(2, '0')} • ${slot.formattedTimeRange}'
        : 'Confirmed';

    return MbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MbAvatar.fromName(name: spec?.name ?? 'Specialist', radius: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spec?.name ?? 'Specialist',
                      style: AppTypography.h3,
                    ),
                    Text(
                      spec?.title ?? '',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildRow('Booking ID', bookingId),
          _buildRow('Child', state.childName ?? 'Adam'),
          _buildRow(
              'Format',
              state.format == 'telehealth'
                  ? 'Video Telehealth (Encrypted)'
                  : 'In-Person Clinic'),
          _buildRow('Date & Time', slotStr),
          _buildRow('Payment Method', state.paymentMethod),
          _buildRow('Escrow Status', 'Held in Escrow (${spec?.feeEgp ?? 0} EGP)'),
          _buildRow(
            'Clinical Record Consent',
            state.consentGranted ? 'Granted (Revocable)' : 'Declined',
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTypography.caption
                  .copyWith(color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              style: AppTypography.label,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
