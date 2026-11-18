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
    required this.surfaceElevated,
    required this.surfaceHighest,
    required this.onBackground,
    required this.onPrimary,
    required this.onSecondary,
    required this.onBrand,
    required this.brandNavy,
    required this.iconColor,
    required this.buttonColor,
    required this.disabledColor,
    required this.error,
    required this.success,
    required this.warning,
    required this.border,
    required this.divider,
    required this.scrim,
    required this.shadow,
    required this.successTint,
    required this.warningTint,
    required this.aiAccent,
    required this.aiTint,
    required this.progressTrack,
    required this.mutedSurface,
    required this.successStrong,
    required this.selectedTint,
  });

  final Color primary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHighest;
  final Color onBackground;
  final Color onPrimary;
  final Color onSecondary;
  final Color onBrand;
  final Color brandNavy;
  final Color iconColor;
  final Color buttonColor;
  final Color disabledColor;
  final Color error;
  final Color success;
  final Color warning;
  final Color border;
  final Color divider;
  final Color scrim;
  final Color shadow;
  final Color successTint;
  final Color warningTint;
  final Color aiAccent;
  final Color aiTint;
  final Color progressTrack;
  final Color mutedSurface;
  final Color successStrong;
  final Color selectedTint;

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

  Color get brandOrange => secondary;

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
    surfaceElevated: AppColors.surface,
    surfaceHighest: AppColors.background,
    onBackground: AppColors.onBackground,
    onPrimary: AppColors.onPrimary,
    onSecondary: AppColors.onSecondary,
    onBrand: AppColors.onBrand,
    brandNavy: AppColors.brandNavy,
    iconColor: AppColors.iconColor,
    buttonColor: AppColors.buttonColor,
    disabledColor: AppColors.disabledColor,
    error: AppColors.error,
    success: AppColors.success,
    warning: AppColors.warning,
    border: AppColors.border,
    divider: AppColors.divider,
    scrim: AppColors.scrim,
    shadow: AppColors.shadow,
    successTint: AppColors.successTint,
    warningTint: AppColors.warningTint,
    aiAccent: AppColors.aiAccent,
    aiTint: AppColors.aiTint,
    progressTrack: AppColors.progressTrack,
    mutedSurface: AppColors.mutedSurface,
    successStrong: AppColors.successStrong,
    selectedTint: AppColors.selectedTint,
  );

  static const AppColorsExtension dark = AppColorsExtension(
    primary: AppColors.darkPrimary,
    secondary: AppColors.darkSecondary,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceElevated: AppColors.darkSurfaceElevated,
    surfaceHighest: AppColors.darkSurfaceHighest,
    onBackground: AppColors.darkOnBackground,
    onPrimary: AppColors.darkOnPrimary,
    onSecondary: AppColors.darkOnSecondary,
    onBrand: AppColors.darkOnBrand,
    brandNavy: AppColors.darkBrandNavy,
    iconColor: AppColors.darkIconColor,
    buttonColor: AppColors.darkPrimary,
    disabledColor: AppColors.darkDisabled,
    error: AppColors.darkError,
    success: AppColors.darkSuccess,
    warning: AppColors.darkWarning,
    border: AppColors.darkBorder,
    divider: AppColors.darkDivider,
    scrim: AppColors.darkScrim,
    shadow: AppColors.darkShadow,
    successTint: AppColors.darkSuccessTint,
    warningTint: AppColors.darkWarningTint,
    aiAccent: AppColors.darkAiAccent,
    aiTint: AppColors.darkAiTint,
    progressTrack: AppColors.darkProgressTrack,
    mutedSurface: AppColors.darkMutedSurface,
    successStrong: AppColors.darkSuccessStrong,
    selectedTint: AppColors.darkSelectedTint,
  );

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceHighest,
    Color? onBackground,
    Color? onPrimary,
    Color? onSecondary,
    Color? onBrand,
    Color? brandNavy,
    Color? iconColor,
    Color? buttonColor,
    Color? disabledColor,
    Color? error,
    Color? success,
    Color? warning,
    Color? border,
    Color? divider,
    Color? scrim,
    Color? shadow,
    Color? successTint,
    Color? warningTint,
    Color? aiAccent,
    Color? aiTint,
    Color? progressTrack,
    Color? mutedSurface,
    Color? successStrong,
    Color? selectedTint,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      onBackground: onBackground ?? this.onBackground,
      onPrimary: onPrimary ?? this.onPrimary,
      onSecondary: onSecondary ?? this.onSecondary,
      onBrand: onBrand ?? this.onBrand,
      brandNavy: brandNavy ?? this.brandNavy,
      iconColor: iconColor ?? this.iconColor,
      buttonColor: buttonColor ?? this.buttonColor,
      disabledColor: disabledColor ?? this.disabledColor,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      scrim: scrim ?? this.scrim,
      shadow: shadow ?? this.shadow,
      successTint: successTint ?? this.successTint,
      warningTint: warningTint ?? this.warningTint,
      aiAccent: aiAccent ?? this.aiAccent,
      aiTint: aiTint ?? this.aiTint,
      progressTrack: progressTrack ?? this.progressTrack,
      mutedSurface: mutedSurface ?? this.mutedSurface,
      successStrong: successStrong ?? this.successStrong,
      selectedTint: selectedTint ?? this.selectedTint,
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
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHighest: Color.lerp(surfaceHighest, other.surfaceHighest, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandNavy: Color.lerp(brandNavy, other.brandNavy, t)!,
      iconColor: Color.lerp(iconColor, other.iconColor, t)!,
      buttonColor: Color.lerp(buttonColor, other.buttonColor, t)!,
      disabledColor: Color.lerp(disabledColor, other.disabledColor, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      successTint: Color.lerp(successTint, other.successTint, t)!,
      warningTint: Color.lerp(warningTint, other.warningTint, t)!,
      aiAccent: Color.lerp(aiAccent, other.aiAccent, t)!,
      aiTint: Color.lerp(aiTint, other.aiTint, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      mutedSurface: Color.lerp(mutedSurface, other.mutedSurface, t)!,
      successStrong: Color.lerp(successStrong, other.successStrong, t)!,
      selectedTint: Color.lerp(selectedTint, other.selectedTint, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColorsExtension get colors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.light;
}
