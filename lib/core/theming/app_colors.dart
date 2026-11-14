import 'package:flutter/material.dart';

/// Single source of truth for application colors.
abstract class AppColors {
  AppColors._();

  // Brand.
  static const Color primary = Color(0xFF2558A7);
  static const Color brandNavy = Color(0xFF16205C);
  static const Color secondary = Color(0xFFDD8548);

  // Background and surfaces.
  static const Color background = Color(0xFFF7F7F3);
  static const Color surface = Color(0xFFFFFFFF);

  // Text.
  static const Color textPrimary = Color(0xFF24342F);
  static const Color textSecondary = Color(0xFF718078);

  // Borders.
  static const Color border = Color(0xFFE2E1D9);

  // Status.
  static const Color successTint = Color(0xFFE7EFE9);
  static const Color warning = Color(0xFF94621F);
  static const Color warningTint = Color(0xFFF7F0DF);

  // AI.
  static const Color aiAccent = Color(0xFF665A91);
  static const Color aiTint = Color(0xFFF0EDF7);

  // Semantic component aliases.
  static const Color iconColor = brandNavy;
  static const Color buttonColor = primary;
  static const Color disabledColor = border;
  static const Color error = warning;
  static const Color success = textSecondary;

  // Legacy aliases.
  static const Color lapis = primary;
  static const Color gold = secondary;

  static const Color ink = textPrimary;
  static const Color inkSoft = textSecondary;

  static const Color parchment = background;
  static const Color parchmentLight = surface;
  static const Color parchmentDeep = border;

  static const Color goldDark = secondary;
  static const Color goldBorder = border;

  static const Color badgeGold = warningTint;
  static const Color badgeGoldText = warning;
  static const Color badgeGoldSubtext = warning;

  static const Color sand = border;

  static const Color badgeOpenBg = successTint;
  static const Color badgeOpenText = textPrimary;

  static const Color badgeUpcomingBg = aiTint;
  static const Color badgeUpcomingText = aiAccent;
}
