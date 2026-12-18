import 'package:flutter/material.dart';

import '../domain/semantic_types.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import '../theme/semantic_styles.dart';

/// Small rounded pill with icon + label.
class MbBadge extends StatelessWidget {
  const MbBadge({
    required this.label,
    required this.foreground,
    required this.background,
    super.key,
    this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadii.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(color: foreground, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Triage level badge — always icon + text, never color alone.
class TriageBadge extends StatelessWidget {
  const TriageBadge(this.level, {super.key});
  final TriageLevel level;

  @override
  Widget build(BuildContext context) {
    final s = level.style;
    return MbBadge(label: level.label, foreground: s.foreground, background: s.background, icon: s.icon);
  }
}

/// Calendar entry type tag.
class CalendarTypeBadge extends StatelessWidget {
  const CalendarTypeBadge(this.type, {super.key});
  final CalendarEntryType type;

  @override
  Widget build(BuildContext context) {
    final s = type.style;
    return MbBadge(label: type.label, foreground: s.foreground, background: s.background, icon: s.icon);
  }
}

/// "Verified Specialist" trust badge.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.label = 'Verified Specialist'});
  final String label;

  @override
  Widget build(BuildContext context) => MbBadge(
        label: label,
        foreground: AppColors.calAppointment,
        background: AppColors.calAppointmentBg,
        icon: Icons.verified_rounded,
      );
}

/// Marketplace "Admin Approved" badge.
class AdminApprovedBadge extends StatelessWidget {
  const AdminApprovedBadge({super.key});

  @override
  Widget build(BuildContext context) => const MbBadge(
        label: 'Admin Approved',
        foreground: AppColors.success,
        background: AppColors.successContainer,
        icon: Icons.workspace_premium_rounded,
      );
}
