import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 4-pt spacing grid.
abstract final class AppSpacing {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// Default horizontal page padding.
  static const page = EdgeInsets.symmetric(horizontal: lg);
}

abstract final class AppRadii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const chip = 12.0;
  static const button = 16.0;
  static const input = 16.0;
  static const card = 20.0;
  static const sheet = 28.0;
  static const pill = 999.0;

  static final cardBorder = BorderRadius.circular(card);
  static final buttonBorder = BorderRadius.circular(button);
  static final inputBorder = BorderRadius.circular(input);
  static final chipBorder = BorderRadius.circular(chip);
}

abstract final class AppRadius {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const full = 999.0;
}

abstract final class AppShadows {
  /// Soft, warm, low-opacity elevation.
  static final soft = [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
  static final raised = [
    BoxShadow(
      color: AppColors.shadow.withValues(alpha: 0.10),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 450);
}
