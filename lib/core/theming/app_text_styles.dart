import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'app_colors.dart';
import 'app_colors_extension.dart';
import 'app_text_theme.dart';

abstract class AppTextStyles {
  static const String _arabicFont = AppFonts.arabic;
  static const String _latinFont = AppFonts.english;
  static const String _arabicBodyFont = AppFonts.arabic;

  static String _font(bool isArabic) => isArabic ? _arabicFont : _latinFont;

  static List<String> _fallback(bool isArabic) => isArabic
      ? const <String>[_latinFont, 'Roboto', 'Arial', 'sans-serif']
      : const <String>[_arabicFont, _arabicBodyFont, 'sans-serif'];

  static bool isArabic(BuildContext context) {
    try {
      final Locale? loc = EasyLocalization.of(context)?.locale;
      if (loc != null) return loc.languageCode == 'ar';
    } catch (_) {}

    try {
      return Localizations.maybeLocaleOf(context)?.languageCode == 'ar';
    } catch (_) {}

    return true;
  }

  // Headings.

  static TextStyle heading24Bold({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.primary,
        height: 1.25,
      );

  static TextStyle heading22Bold({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.brandNavy,
        height: 1.3,
      );

  static TextStyle heading18Bold({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        height: 1.35,
      );

  static TextStyle heading16Bold({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.secondary,
        height: 1.3,
      );

  static TextStyle heading15Bold({
    required bool isArabic,
    Color? color,
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic),
    fontFamilyFallback: _fallback(isArabic),
    fontSize: 15.sp,
    fontWeight: FontWeight.w700,
    color: color ?? (isSelected ? AppColors.surface : AppColors.textPrimary),
  );

  // Body.

  static TextStyle body14Regular({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: isArabic ? _arabicBodyFont : _latinFont,
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle body13Regular({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 13.sp,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.45,
      );

  static TextStyle body12Regular({
    required bool isArabic,
    Color? color,
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic),
    fontFamilyFallback: _fallback(isArabic),
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: color ?? (isSelected ? AppColors.surface : AppColors.textSecondary),
  );

  // Actions.

  static TextStyle button15Bold({
    required bool isArabic,
    Color? color,
    double? fontSize,
  }) => TextStyle(
    fontFamily: _font(isArabic),
    fontFamilyFallback: _fallback(isArabic),
    fontSize: fontSize ?? 15.sp,
    fontWeight: FontWeight.w700,
    color: color ?? AppColors.surface,
  );

  static TextStyle link13SemiBold({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.primary,
        decoration: TextDecoration.underline,
        decorationColor: color ?? AppColors.primary,
      );

  static TextStyle caption11Medium({required bool isArabic, Color? color}) =>
      TextStyle(
        fontFamily: _font(isArabic),
        fontFamilyFallback: _fallback(isArabic),
        fontSize: 11.sp,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textSecondary,
      );

  // Navigation.

  static TextStyle bottomNavLabel(
    BuildContext context, {
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 10.sp,
    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
    color: isSelected ? context.colors.primary : context.colors.textSecondary,
  );

  // Saved tabs.

  static TextStyle savedTabTitle(
    BuildContext context, {
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 11.sp,
    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
    color: isSelected ? context.colors.primary : context.colors.textSecondary,
  );

  static TextStyle savedTabBadge(
    BuildContext context, {
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 10.sp,
    fontWeight: FontWeight.bold,
    color: isSelected ? context.colors.secondary : context.colors.textSecondary,
  );

  // Search.

  static TextStyle searchInputText(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 14.sp,
    color: context.colors.textPrimary,
  );

  static TextStyle searchInputHint(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 13.sp,
    color: context.colors.textSecondary,
  );

  static TextStyle searchFilterChip(
    BuildContext context, {
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 12.sp,
    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
    color: isSelected ? context.colors.primary : context.colors.textPrimary,
  );

  static TextStyle searchSectionHeader(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 13.sp,
    fontWeight: FontWeight.bold,
    color: context.colors.brandNavy,
  );

  // Bottom sheets.

  static TextStyle bottomSheetTitle(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 16.sp,
    fontWeight: FontWeight.bold,
    color: context.colors.brandNavy,
  );

  static TextStyle bottomSheetAction(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
    color: context.colors.secondary,
  );

  static TextStyle bottomSheetItemTitle(
    BuildContext context, {
    bool isSelected = false,
  }) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 14.sp,
    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
    color: context.colors.textPrimary,
  );

  static TextStyle bottomSheetItemSubtitle(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 11.sp,
    color: context.colors.textSecondary,
  );

  // Access guard.

  static TextStyle accessGuardTitle(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 16.sp,
    fontWeight: FontWeight.bold,
    color: context.colors.brandNavy,
  );

  // Guest mode.

  static TextStyle guestBannerMessage(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 12.sp,
    color: context.colors.textPrimary,
    height: 1.3,
  );

  static TextStyle guestBannerButton(BuildContext context) => TextStyle(
    fontFamily: _font(isArabic(context)),
    fontFamilyFallback: _fallback(isArabic(context)),
    fontSize: 13.sp,
    fontWeight: FontWeight.bold,
    color: context.colors.surface,
  );
}
