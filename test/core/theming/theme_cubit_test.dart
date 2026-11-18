import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serv5_hub/core/theming/app_theme_mode.dart';
import 'package:serv5_hub/core/theming/theme_cubit.dart';
import 'package:serv5_hub/core/theming/theme_service.dart';
import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppThemeMode', () {
    test('maps storage values and falls back to light', () {
      expect(AppThemeMode.light.storageValue, 'light');
      expect(AppThemeMode.dark.storageValue, 'dark');
      expect(AppThemeMode.system.storageValue, 'system');
      expect(AppThemeModeX.fromStorage('dark'), AppThemeMode.dark);
      expect(AppThemeModeX.fromStorage('system'), AppThemeMode.system);
      expect(AppThemeModeX.fromStorage('light'), AppThemeMode.light);
      expect(AppThemeModeX.fromStorage('unexpected'), AppThemeMode.light);
      expect(AppThemeModeX.fromStorage(null), AppThemeMode.light);
    });

    test('cycles light, dark, system', () {
      expect(AppThemeMode.light.next, AppThemeMode.dark);
      expect(AppThemeMode.dark.next, AppThemeMode.system);
      expect(AppThemeMode.system.next, AppThemeMode.light);
    });

    test('maps to Material ThemeMode and resolves system brightness', () {
      expect(AppThemeMode.light.materialThemeMode, ThemeMode.light);
      expect(AppThemeMode.dark.materialThemeMode, ThemeMode.dark);
      expect(AppThemeMode.system.materialThemeMode, ThemeMode.system);

      expect(AppThemeMode.light.resolvedIsDark(Brightness.dark), isFalse);
      expect(AppThemeMode.dark.resolvedIsDark(Brightness.light), isTrue);
      expect(AppThemeMode.system.resolvedIsDark(Brightness.dark), isTrue);
      expect(AppThemeMode.system.resolvedIsDark(Brightness.light), isFalse);
    });
  });

  group('ThemeService', () {
    late SharedPrefsHelper prefsHelper;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      prefsHelper = SharedPrefsHelper(sharedPreferences: preferences);
    });

    test('defaults to light when nothing is stored', () {
      expect(ThemeService(prefsHelper).read(), AppThemeMode.light);
    });

    test('persists the selected mode', () async {
      final ThemeService service = ThemeService(prefsHelper);
      await service.save(AppThemeMode.system);
      expect(service.read(), AppThemeMode.system);
      expect(prefsHelper.getString(StorageKeys.themeMode), 'system');
    });
  });

  group('ThemeCubit', () {
    late SharedPrefsHelper prefsHelper;
    late ThemeService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      prefsHelper = SharedPrefsHelper(sharedPreferences: preferences);
      service = ThemeService(prefsHelper);
    });

    test('restores the persisted mode', () async {
      await service.save(AppThemeMode.dark);
      final ThemeCubit cubit = ThemeCubit(service);
      expect(cubit.state, AppThemeMode.dark);
      await cubit.close();
    });

    test('emits and persists a new mode', () async {
      final ThemeCubit cubit = ThemeCubit(service);
      final List<AppThemeMode> states = <AppThemeMode>[];
      final listener = cubit.stream.listen(states.add);

      await cubit.setMode(AppThemeMode.dark);
      expect(cubit.state, AppThemeMode.dark);
      expect(service.read(), AppThemeMode.dark);
      expect(states, <AppThemeMode>[AppThemeMode.dark]);

      await listener.cancel();
      await cubit.close();
    });

    test('does not emit when the mode is unchanged', () async {
      final ThemeCubit cubit = ThemeCubit(service);
      int emissions = 0;
      final listener = cubit.stream.listen((_) => emissions++);

      await cubit.setMode(AppThemeMode.light);
      expect(emissions, 0);

      await listener.cancel();
      await cubit.close();
    });

    test('cycles through all modes', () async {
      final ThemeCubit cubit = ThemeCubit(service);
      await cubit.cycleMode();
      expect(cubit.state, AppThemeMode.dark);
      await cubit.cycleMode();
      expect(cubit.state, AppThemeMode.system);
      await cubit.cycleMode();
      expect(cubit.state, AppThemeMode.light);
      await cubit.close();
    });
  });
}
