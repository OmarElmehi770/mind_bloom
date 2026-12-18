import 'package:flutter/material.dart';

import '../domain/semantic_types.dart';
import 'app_colors.dart';

/// Visual treatment for a semantic type: foreground, background and icon.
class SemanticStyle {
  const SemanticStyle(this.foreground, this.background, this.icon);
  final Color foreground;
  final Color background;
  final IconData icon;
}

extension TriageLevelStyle on TriageLevel {
  SemanticStyle get style => switch (this) {
        TriageLevel.green =>
          const SemanticStyle(AppColors.triageGreen, AppColors.triageGreenBg, Icons.eco_rounded),
        TriageLevel.orange => const SemanticStyle(
            AppColors.triageOrange, AppColors.triageOrangeBg, Icons.visibility_rounded),
        TriageLevel.red => const SemanticStyle(
            AppColors.triageRed, AppColors.triageRedBg, Icons.medical_services_rounded),
      };
}

extension CalendarEntryTypeStyle on CalendarEntryType {
  SemanticStyle get style => switch (this) {
        CalendarEntryType.appointment => const SemanticStyle(
            AppColors.calAppointment, AppColors.calAppointmentBg, Icons.medical_information_rounded),
        CalendarEntryType.aiTask => const SemanticStyle(
            AppColors.calAiTask, AppColors.calAiTaskBg, Icons.auto_awesome_rounded),
        CalendarEntryType.game => const SemanticStyle(
            AppColors.calGame, AppColors.calGameBg, Icons.extension_rounded),
        CalendarEntryType.reminder => const SemanticStyle(
            AppColors.calReminder, AppColors.calReminderBg, Icons.notifications_active_rounded),
      };
}
