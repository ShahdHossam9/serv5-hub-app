import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.primary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.surface,
    required this.iconColor,
    required this.buttonColor,
    required this.disabledColor,
    required this.error,
    required this.success,
    required this.warning,
    required this.border,
    required this.successTint,
    required this.warningTint,
    required this.aiAccent,
    required this.aiTint,
  });

  final Color primary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color background;
  final Color surface;
  final Color iconColor;
  final Color buttonColor;
  final Color disabledColor;
  final Color error;
  final Color success;
  final Color warning;
  final Color border;
  final Color successTint;
  final Color warningTint;
  final Color aiAccent;
  final Color aiTint;

  // Legacy aliases.
  Color get parchment => background;
  Color get parchmentLight => surface;
  Color get parchmentDeep => border;

  Color get lapis => primary;
  Color get lapisDeep => brandNavy;

  Color get gold => secondary;
  Color get goldLight => secondary;

  Color get ink => textPrimary;
  Color get inkSoft => textSecondary;

  bool get isDark => background.computeLuminance() < 0.5;

  Color get brandNavy => AppColors.brandNavy;
  Color get brandOrange => AppColors.secondary;

  Color get goldDark => secondary;
  Color get goldBorder => border;

  Color get badgeGold => warningTint;
  Color get badgeGoldText => warning;
  Color get badgeGoldSubtext => warning;

  Color get sand => border;

  Color get badgeOpenBg => successTint;
  Color get badgeOpenText => textPrimary;

  Color get badgeUpcomingBg => aiTint;
  Color get badgeUpcomingText => aiAccent;

  static const AppColorsExtension light = AppColorsExtension(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    background: AppColors.background,
    surface: AppColors.surface,
    iconColor: AppColors.iconColor,
    buttonColor: AppColors.buttonColor,
    disabledColor: AppColors.disabledColor,
    error: AppColors.error,
    success: AppColors.success,
    warning: AppColors.warning,
    border: AppColors.border,
    successTint: AppColors.successTint,
    warningTint: AppColors.warningTint,
    aiAccent: AppColors.aiAccent,
    aiTint: AppColors.aiTint,
  );

  // Same approved palette, without introducing additional colors.
  static const AppColorsExtension dark = AppColorsExtension(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    background: AppColors.background,
    surface: AppColors.surface,
    iconColor: AppColors.brandNavy,
    buttonColor: AppColors.primary,
    disabledColor: AppColors.border,
    error: AppColors.warning,
    success: AppColors.textSecondary,
    warning: AppColors.warning,
    border: AppColors.border,
    successTint: AppColors.successTint,
    warningTint: AppColors.warningTint,
    aiAccent: AppColors.aiAccent,
    aiTint: AppColors.aiTint,
  );

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? background,
    Color? surface,
    Color? iconColor,
    Color? buttonColor,
    Color? disabledColor,
    Color? error,
    Color? success,
    Color? warning,
    Color? border,
    Color? successTint,
    Color? warningTint,
    Color? aiAccent,
    Color? aiTint,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      iconColor: iconColor ?? this.iconColor,
      buttonColor: buttonColor ?? this.buttonColor,
      disabledColor: disabledColor ?? this.disabledColor,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      border: border ?? this.border,
      successTint: successTint ?? this.successTint,
      warningTint: warningTint ?? this.warningTint,
      aiAccent: aiAccent ?? this.aiAccent,
      aiTint: aiTint ?? this.aiTint,
    );
  }

  @override
  AppColorsExtension lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;

    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      iconColor: Color.lerp(iconColor, other.iconColor, t)!,
      buttonColor: Color.lerp(buttonColor, other.buttonColor, t)!,
      disabledColor: Color.lerp(disabledColor, other.disabledColor, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      border: Color.lerp(border, other.border, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      aiAccent: Color.lerp(aiAccent, other.aiAccent, t)!,
      aiTint: Color.lerp(aiTint, other.aiTint, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.light;
}
