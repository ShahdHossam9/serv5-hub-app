import 'package:flutter/material.dart';

import 'app_colors_extension.dart';
import 'app_text_styles.dart';
import 'app_text_theme.dart';

export 'app_colors.dart';
export 'app_text_styles.dart';

abstract class FontStyles {
  FontStyles._();

  static const String kufi = AppFonts.arabic;
  static const String naskh = AppFonts.arabic;
  static const String sans = AppFonts.english;

  static String _font(BuildContext context) =>
      AppFonts.forLocale(Localizations.localeOf(context));

  static TextStyle brandTitle(BuildContext context, {Color? color}) =>
      AppTextStyles.heading24Bold(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.primary,
      );

  static TextStyle brandSubtitle(BuildContext context, {Color? color}) =>
      AppTextStyles.heading16Bold(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.secondary,
      );

  static TextStyle brandTagline(BuildContext context, {Color? color}) =>
      AppTextStyles.body13Regular(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.textSecondary,
      );

  static TextStyle screenTitle(BuildContext context, {Color? color}) =>
      AppTextStyles.heading22Bold(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.onBackground,
      );

  static TextStyle screenSubtitle(BuildContext context, {Color? color}) =>
      AppTextStyles.body13Regular(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.textSecondary,
      );

  static TextStyle cardTitle(
    BuildContext context, {
    bool isSelected = false,
    Color? color,
  }) => AppTextStyles.heading15Bold(
    isArabic: AppTextStyles.isArabic(context),
    context: context,
    isSelected: isSelected,
    color:
        color ??
        (isSelected ? context.colors.onPrimary : context.colors.textPrimary),
  );

  static TextStyle cardSubtitle(
    BuildContext context, {
    bool isSelected = false,
    Color? color,
  }) => AppTextStyles.body12Regular(
    isArabic: AppTextStyles.isArabic(context),
    context: context,
    isSelected: isSelected,
    color:
        color ??
        (isSelected
            ? context.colors.onPrimary.withValues(alpha: 0.85)
            : context.colors.textSecondary),
  );

  static TextStyle buttonText(
    BuildContext context, {
    Color? color,
    double? fontSize,
  }) => AppTextStyles.button15Bold(
    isArabic: AppTextStyles.isArabic(context),
    context: context,
    color: color ?? context.colors.onPrimary,
    fontSize: fontSize,
  );

  static TextStyle inputHint(BuildContext context, {Color? color}) =>
      AppTextStyles.body13Regular(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.textSecondary,
      );

  static TextStyle linkText(BuildContext context, {Color? color}) =>
      AppTextStyles.link13SemiBold(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.primary,
      );

  static TextStyle body(BuildContext context, {Color? color}) =>
      AppTextStyles.body14Regular(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.textPrimary,
      );

  static TextStyle caption(BuildContext context, {Color? color}) =>
      AppTextStyles.caption11Medium(
        isArabic: AppTextStyles.isArabic(context),
        context: context,
        color: color ?? context.colors.textSecondary,
      );

  static TextStyle sectionTitle(
    BuildContext context, {
    Color? color,
    double? fontSize,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize ?? 16.5,
    fontWeight: FontWeight.w700,
    color: color ?? context.colors.onBackground,
    height: 1.2,
  );

  static TextStyle sectionSubtitle(
    BuildContext context, {
    Color? color,
    double? fontSize,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize ?? 11.5,
    fontWeight: FontWeight.w400,
    color: color ?? context.colors.textSecondary,
  );

  static TextStyle kufiBold(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w700,
    color: color ?? context.colors.textPrimary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle kufiSemiBold(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w600,
    color: color ?? context.colors.textPrimary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle kufiMedium(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color ?? context.colors.textPrimary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle sansRegular(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w400,
    color: color ?? context.colors.textSecondary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle sansMedium(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color ?? context.colors.textSecondary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle sansSemiBold(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w600,
    color: color ?? context.colors.textPrimary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle sansBold(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w700,
    color: color ?? context.colors.textPrimary,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle naskhMedium(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color ?? context.colors.textPrimary,
    height: height ?? 1.5,
    letterSpacing: letterSpacing,
  );

  static TextStyle naskhRegular(
    BuildContext context, {
    required double fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: _font(context),
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w400,
    color: color ?? context.colors.textPrimary,
    height: height ?? 1.5,
    letterSpacing: letterSpacing,
  );
}
