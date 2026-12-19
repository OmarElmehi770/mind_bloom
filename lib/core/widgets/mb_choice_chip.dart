import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

class MbChoiceChip extends StatelessWidget {
  const MbChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
    this.icon,
    this.selectedColor = AppColors.primaryContainer,
    this.selectedForeground = AppColors.primaryDark,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;
  final Color selectedColor;
  final Color selectedForeground;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? selectedForeground : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? selectedColor : AppColors.surface,
          borderRadius: AppRadii.chipBorder,
          border: Border.all(
            color: selected
                ? selectedForeground.withValues(alpha: 0.5)
                : AppColors.outline,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadii.chipBorder,
            onTap: () => onSelected(!selected),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Text(label, style: AppTypography.label.copyWith(color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
