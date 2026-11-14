import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import 'app_colors_extension.dart';

TextTheme buildAppTextTheme(AppColorsExtension colors) {
  return TextTheme(
    displaySmall: TextStyle(
      color: colors.brandNavy,
      fontFamily: 'NotoKufiArabic',
      fontSize: 30.sp,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ),
    headlineSmall: TextStyle(
      color: colors.brandNavy,
      fontFamily: 'NotoKufiArabic',
      fontSize: 22.sp,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    titleLarge: TextStyle(
      color: colors.textPrimary,
      fontFamily: 'NotoKufiArabic',
      fontSize: 18.sp,
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    titleMedium: TextStyle(
      color: colors.textPrimary,
      fontFamily: 'NotoKufiArabic',
      fontSize: 15.sp,
      fontWeight: FontWeight.w700,
      height: 1.35,
    ),
    bodyLarge: TextStyle(
      color: colors.textPrimary,
      fontFamily: 'NotoNaskhArabic',
      fontSize: 15.sp,
      height: 1.55,
    ),
    bodyMedium: TextStyle(
      color: colors.textPrimary,
      fontFamily: 'NotoSans',
      fontSize: 13.sp,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      color: colors.textSecondary,
      fontFamily: 'NotoSans',
      fontSize: 12.sp,
      height: 1.45,
    ),
    labelLarge: TextStyle(
      color: colors.surface,
      fontFamily: 'NotoKufiArabic',
      fontFamilyFallback: const ['NotoSans', 'Roboto', 'sans-serif'],
      fontSize: 14.sp,
      fontWeight: FontWeight.w700,
    ),
  );
}
