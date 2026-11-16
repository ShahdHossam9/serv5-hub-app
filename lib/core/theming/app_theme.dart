import 'package:flutter/material.dart';

import 'app_colors_extension.dart';
import 'app_text_theme.dart';

abstract class AppTheme {
  AppTheme._();

  static ThemeData get light => lightForLocale(const Locale('en'));

  static ThemeData lightForLocale(Locale locale) => _buildTheme(
    brightness: Brightness.light,
    colors: AppColorsExtension.light,
    locale: locale,
  );

  static ThemeData get dark => darkForLocale(const Locale('en'));

  static ThemeData darkForLocale(Locale locale) => _buildTheme(
    brightness: Brightness.dark,
    colors: AppColorsExtension.dark,
    locale: locale,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColorsExtension colors,
    required Locale locale,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      primaryColor: colors.primary,

      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.surface,
        secondary: colors.secondary,
        onSecondary: colors.surface,
        error: colors.error,
        onError: colors.surface,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        outline: colors.border,
        outlineVariant: colors.border,
        primaryContainer: colors.aiTint,
        onPrimaryContainer: colors.aiAccent,
        secondaryContainer: colors.warningTint,
        onSecondaryContainer: colors.warning,
        surfaceContainerHighest: colors.background,
      ),

      extensions: <ThemeExtension<dynamic>>[colors],

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.brandNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: colors.brandNavy),
        titleTextStyle: TextStyle(
          color: colors.brandNavy,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          fontFamily: AppFonts.forLocale(locale),
        ),
      ),

      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
      ),

      dividerTheme: DividerThemeData(color: colors.border, thickness: 1),

      iconTheme: IconThemeData(color: colors.iconColor),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.buttonColor,
          foregroundColor: colors.surface,
          disabledBackgroundColor: colors.disabledColor,
          disabledForegroundColor: colors.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.primary),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(
          color: colors.textSecondary,
          fontFamily: AppFonts.forLocale(locale),
        ),
        labelStyle: TextStyle(
          color: colors.textSecondary,
          fontFamily: AppFonts.forLocale(locale),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: colors.error, width: 1.5),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titleTextStyle: TextStyle(
          color: colors.textPrimary,
          fontFamily: AppFonts.forLocale(locale),
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(
          color: colors.textPrimary,
          fontFamily: AppFonts.forLocale(locale),
          fontSize: 14,
          height: 1.5,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.brandNavy,
        contentTextStyle: TextStyle(
          color: colors.surface,
          fontFamily: AppFonts.forLocale(locale),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : colors.surface,
        ),
        checkColor: WidgetStateProperty.all(colors.surface),
        side: BorderSide(color: colors.border),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? colors.surface
              : colors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : colors.border,
        ),
      ),

      textTheme: buildAppTextTheme(colors, locale),

      splashColor: colors.primary.withValues(alpha: 0.08),
      highlightColor: colors.primary.withValues(alpha: 0.04),
      hoverColor: colors.primary.withValues(alpha: 0.04),
      focusColor: colors.primary.withValues(alpha: 0.08),
    );
  }
}
