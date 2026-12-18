import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale: Nunito for headings, Inter for body/UI.
abstract final class AppTypography {
  static const headingFamily = 'Nunito';
  static const bodyFamily = 'Inter';

  static const display = TextStyle(
    fontFamily: headingFamily,
    fontSize: 32,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
  static const h1 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 26,
    height: 1.25,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );
  static const h2 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 22,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const h3 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 18,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const bodyLarge = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  static const body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  static const bodyMedium = body;
  static const label = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  static const button = label;
  static const caption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const overline = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 11,
    height: 1.3,
    letterSpacing: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static TextTheme get textTheme => const TextTheme(
        displayLarge: display,
        displayMedium: display,
        displaySmall: h1,
        headlineLarge: h1,
        headlineMedium: h2,
        headlineSmall: h3,
        titleLarge: h2,
        titleMedium: h3,
        titleSmall: label,
        bodyLarge: bodyLarge,
        bodyMedium: body,
        bodySmall: caption,
        labelLarge: label,
        labelMedium: label,
        labelSmall: overline,
      );
}
