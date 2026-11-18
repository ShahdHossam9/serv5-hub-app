import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'app_colors_extension.dart';

abstract class AppFonts {
  AppFonts._();

  static const String english = 'PlusJakartaSans';
  static const String arabic = 'IBMPlexSansArabic';

  static String forLocale(Locale locale) =>
      locale.languageCode == 'ar' ? arabic : english;
}

TextTheme buildAppTextTheme(AppColorsExtension colors, Locale locale) {
  final String fontFamily = AppFonts.forLocale(locale);

  return TextTheme(
    displaySmall: TextStyle(
      color: colors.onBackground,
      fontFamily: fontFamily,
      fontSize: 30.sp,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ),
    headlineSmall: TextStyle(
      color: colors.onBackground,
      fontFamily: fontFamily,
      fontSize: 22.sp,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    titleLarge: TextStyle(
      color: colors.textPrimary,
      fontFamily: fontFamily,
      fontSize: 18.sp,
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    titleMedium: TextStyle(
      color: colors.textPrimary,
      fontFamily: fontFamily,
      fontSize: 15.sp,
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    bodyLarge: TextStyle(
      color: colors.textPrimary,
      fontFamily: fontFamily,
      fontSize: 15.sp,
      height: 1.55,
    ),
    bodyMedium: TextStyle(
      color: colors.textPrimary,
      fontFamily: fontFamily,
      fontSize: 13.sp,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      color: colors.textSecondary,
      fontFamily: fontFamily,
      fontSize: 12.sp,
      height: 1.45,
    ),
    labelLarge: TextStyle(
      color: colors.onPrimary,
      fontFamily: fontFamily,
      fontSize: 14.sp,
      fontWeight: FontWeight.w700,
    ),
  );
}
