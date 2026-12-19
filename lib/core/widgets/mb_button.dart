import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

enum MbButtonVariant { primary, secondary, outline, ghost, danger }

class MbButton extends StatefulWidget {
  const MbButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = MbButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.compact = false,
  });

  const MbButton.primary({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.compact = false,
  }) : variant = MbButtonVariant.primary;

  const MbButton.secondary({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.compact = false,
  }) : variant = MbButtonVariant.secondary;

  const MbButton.danger({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.compact = false,
  }) : variant = MbButtonVariant.danger;

  const MbButton.outline({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.compact = false,
  }) : variant = MbButtonVariant.outline;

  final String label;
  final VoidCallback? onPressed;
  final MbButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final bool compact;

  @override
  State<MbButton> createState() => _MbButtonState();
}

class _MbButtonState extends State<MbButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  ({Color bg, Color fg, BorderSide? border}) get _colors =>
      switch (widget.variant) {
        MbButtonVariant.primary => (
          bg: AppColors.primary,
          fg: AppColors.textOnPrimary,
          border: null,
        ),
        MbButtonVariant.secondary => (
          bg: AppColors.secondaryContainer,
          fg: AppColors.secondaryDark,
          border: null,
        ),
        MbButtonVariant.outline => (
          bg: AppColors.surface,
          fg: AppColors.primaryDark,
          border: const BorderSide(color: AppColors.outline, width: 1.4),
        ),
        MbButtonVariant.ghost => (
          bg: Colors.transparent,
          fg: AppColors.primaryDark,
          border: null,
        ),
        MbButtonVariant.danger => (
          bg: AppColors.error,
          fg: AppColors.textOnPrimary,
          border: null,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final height = widget.compact ? 40.0 : 52.0;

    final content = widget.isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: c.fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: widget.compact ? 18 : 20, color: c.fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(
                    color: c.fg,
                    fontSize: widget.compact ? 14 : 16,
                  ),
                ),
              ),
            ],
          );

    final button = AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: AppDurations.fast,
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        duration: AppDurations.fast,
        opacity: widget.onPressed == null ? 0.5 : 1,
        child: Material(
          color: c.bg,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
            side: c.border ?? BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _enabled ? widget.onPressed : null,
            onHighlightChanged: (v) => setState(() => _pressed = v && _enabled),
            child: Container(
              height: height,
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? AppSpacing.lg : AppSpacing.xl,
              ),
              alignment: Alignment.center,
              child: content,
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.isLoading ? '${widget.label}, loading' : null,
      child: widget.expand
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
  }
}
