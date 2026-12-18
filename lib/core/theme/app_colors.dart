import 'package:flutter/material.dart';

/// MindBloom "Calm Bloom" palette.
///
/// Brand, neutral and semantic tokens. Semantic colors (triage, calendar)
/// must always be paired with an icon/label — never convey meaning by color
/// alone.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF3E9C9A); // Bloom Teal
  static const primaryDark = Color(0xFF2C7472);
  static const primaryContainer = Color(0xFFD7EFEC);
  static const secondary = Color(0xFFF2A285); // Warm Peach
  static const secondaryDark = Color(0xFFB8613F);
  static const secondaryContainer = Color(0xFFFDE6DC);
  static const tertiary = Color(0xFF9B8FE0); // Lavender (AI identity)
  static const tertiaryDark = Color(0xFF6A5CC4);
  static const tertiaryContainer = Color(0xFFECE9FA);

  // Neutrals
  static const background = Color(0xFFFFF9F3); // Cream
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF5EFE8);
  static const textPrimary = Color(0xFF2E2A33);
  static const textSecondary = Color(0xFF6E6875);
  static const textOnPrimary = Color(0xFFFFFFFF);
  static const outline = Color(0xFFE7DFD6);
  static const shadow = Color(0xFF2E2A33);

  // Feedback
  static const success = Color(0xFF3FA772);
  static const successContainer = Color(0xFFE3F5EA);
  static const warning = Color(0xFFE8893B);
  static const warningContainer = Color(0xFFFDEEDF);
  static const error = Color(0xFFD9525E);
  static const errorContainer = Color(0xFFFBE3E5);
  static const emergency = Color(0xFFC62828);

  // Triage
  static const triageGreen = Color(0xFF3FA772);
  static const triageGreenBg = Color(0xFFE3F5EA);
  static const triageOrange = Color(0xFFE8893B);
  static const triageOrangeBg = Color(0xFFFDEEDF);
  static const triageRed = Color(0xFFD9525E);
  static const triageRedBg = Color(0xFFFBE3E5);

  // Calendar
  static const calAppointment = Color(0xFF4C84E8);
  static const calAppointmentBg = Color(0xFFE3ECFC);
  static const calAiTask = Color(0xFFEE9440);
  static const calAiTaskBg = Color(0xFFFDEEDF);
  static const calGame = Color(0xFF8E6FE0);
  static const calGameBg = Color(0xFFEEE8FB);
  static const calReminder = Color(0xFF4CAF7D);
  static const calReminderBg = Color(0xFFE3F5EA);

  /// Soft pastel backgrounds used for child avatars / decorative tiles.
  static const avatarPalette = <Color>[
    Color(0xFFFDE6DC),
    Color(0xFFD7EFEC),
    Color(0xFFECE9FA),
    Color(0xFFFFF1C9),
    Color(0xFFE3ECFC),
  ];

  // Palette scale aliases (mapped to Calm Bloom brand tokens)
  static const terracotta = Color(0xFFC85A32);
  static const primary50 = Color(0xFFEFF8F7);
  static const primary100 = primaryContainer;
  static const primary300 = Color(0xFF83C5C3);
  static const primary600 = primary;
  static const primary700 = primaryDark;
  static const primary800 = Color(0xFF1F5250);

  static const secondary100 = secondaryContainer;
  static const secondary500 = secondary;
  static const secondary600 = Color(0xFFD97E5D);
  static const secondary700 = secondaryDark;

  static const amber50 = Color(0xFFFFF7ED);
  static const amber600 = warning;
  static const amber700 = Color(0xFFC76F26);

  static const success50 = successContainer;
  static const success500 = success;
  static const success600 = Color(0xFF338B5E);

  static const error50 = Color(0xFFFDF2F2);
  static const error100 = errorContainer;
  static const error500 = error;
  static const error600 = Color(0xFFB83D48);
  static const error700 = Color(0xFF962D36);

  static const neutral50 = Color(0xFFFCF9F6);
  static const neutral100 = surfaceMuted;
  static const neutral200 = outline;
  static const neutral300 = Color(0xFFD6CBC0);
  static const neutral400 = Color(0xFFA89F95);
  static const neutral500 = Color(0xFF8A8177);
  static const neutral600 = textSecondary;
  static const neutral700 = Color(0xFF4F4955);
  static const neutral800 = Color(0xFF3B3542);
  static const neutral900 = textPrimary;
}
