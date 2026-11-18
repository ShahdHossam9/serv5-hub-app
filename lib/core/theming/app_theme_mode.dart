import 'package:flutter/material.dart';

/// The three appearance options offered to the user.
enum AppThemeMode { light, dark, system }

extension AppThemeModeX on AppThemeMode {
  String get storageValue => switch (this) {
    AppThemeMode.light => 'light',
    AppThemeMode.dark => 'dark',
    AppThemeMode.system => 'system',
  };

  ThemeMode get materialThemeMode => switch (this) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    AppThemeMode.system => ThemeMode.system,
  };

  AppThemeMode get next => switch (this) {
    AppThemeMode.light => AppThemeMode.dark,
    AppThemeMode.dark => AppThemeMode.system,
    AppThemeMode.system => AppThemeMode.light,
  };

  bool resolvedIsDark(Brightness platformBrightness) => switch (this) {
    AppThemeMode.light => false,
    AppThemeMode.dark => true,
    AppThemeMode.system => platformBrightness == Brightness.dark,
  };

  static AppThemeMode fromStorage(String? value) => switch (value) {
    'dark' => AppThemeMode.dark,
    'system' => AppThemeMode.system,
    _ => AppThemeMode.light,
  };
}
