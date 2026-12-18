import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/mb_badges.dart';
import '../../domain/entities/treatment_plan.dart';

class TreatmentPlanStatusBadge extends StatelessWidget {
  const TreatmentPlanStatusBadge(this.status, {super.key});

  final TreatmentPlanStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, icon) = switch (status) {
      TreatmentPlanStatus.draft => (
          AppColors.neutral700,
          AppColors.surfaceMuted,
          Icons.edit_note_rounded,
        ),
      TreatmentPlanStatus.pendingReview => (
          AppColors.amber700,
          AppColors.warningContainer,
          Icons.rate_review_outlined,
        ),
      TreatmentPlanStatus.modificationRequested => (
          AppColors.secondaryDark,
          AppColors.secondaryContainer,
          Icons.tune_rounded,
        ),
      TreatmentPlanStatus.approved ||
      TreatmentPlanStatus.pendingPayment =>
        (
          AppColors.calAppointment,
          AppColors.calAppointmentBg,
          Icons.receipt_long_rounded,
        ),
      TreatmentPlanStatus.active => (
          AppColors.primaryDark,
          AppColors.primaryContainer,
          Icons.play_circle_outline_rounded,
        ),
      TreatmentPlanStatus.completed => (
          AppColors.success,
          AppColors.successContainer,
          Icons.check_circle_outline_rounded,
        ),
      TreatmentPlanStatus.cancelled ||
      TreatmentPlanStatus.declined =>
        (
          AppColors.error,
          AppColors.errorContainer,
          Icons.cancel_outlined,
        ),
    };

    return MbBadge(
      label: status.displayName,
      foreground: fg,
      background: bg,
      icon: icon,
    );
  }
}

class TreatmentSessionStatusBadge extends StatelessWidget {
  const TreatmentSessionStatusBadge(this.status, {super.key});

  final TreatmentSessionStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, icon) = switch (status) {
      TreatmentSessionStatus.scheduled => (
          AppColors.calAppointment,
          AppColors.calAppointmentBg,
          Icons.event_available_rounded,
        ),
      TreatmentSessionStatus.completed => (
          AppColors.success,
          AppColors.successContainer,
          Icons.check_circle_outline_rounded,
        ),
      TreatmentSessionStatus.rescheduled => (
          AppColors.amber700,
          AppColors.warningContainer,
          Icons.update_rounded,
        ),
      TreatmentSessionStatus.cancelled ||
      TreatmentSessionStatus.noShow =>
        (
          AppColors.error,
          AppColors.errorContainer,
          Icons.event_busy_rounded,
        ),
    };

    return MbBadge(
      label: status.displayName,
      foreground: fg,
      background: bg,
      icon: icon,
    );
  }
}
