import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// Persistent notice that AI output is automated, preliminary guidance and
/// not a diagnosis (FR-12, NFR-28).
class AiDisclaimerBanner extends StatelessWidget {
  const AiDisclaimerBanner({super.key, this.compact = false});
  final bool compact;

  static const text =
      'Bloom AI offers automated, preliminary guidance — not a medical diagnosis. '
      'Always consult a qualified specialist about your child\'s health.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.chip),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.tertiaryDark),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(color: AppColors.tertiaryDark),
              maxLines: compact ? 2 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
            ),
          ),
        ],
      ),
    );
  }
}
