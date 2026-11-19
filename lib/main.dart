import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/service_locator.dart';
import 'core/network/api_service.dart';
import 'core/network/auth_session_manager.dart';
import 'core/network/tocken_storage_service.dart';
import 'core/services/screen_orientation_service.dart';
import 'core/utils/shared_prefrences_helper.dart';
export 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenOrientationService.instance.lockPortrait(isDarkMode: true);
  await EasyLocalization.ensureInitialized();
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final SharedPrefsHelper prefsHelper = SharedPrefsHelper(
    sharedPreferences: preferences,
  );
  final TokenStorageService tokenStorage = TokenStorageService();
  final AuthSessionManager sessionManager = AuthSessionManager(
    tokenStorage: tokenStorage,
    prefsHelper: prefsHelper,
  );
  if (!getIt.isRegistered<TokenStorageService>()) {
    getIt.registerSingleton<TokenStorageService>(tokenStorage);
  }
  if (!getIt.isRegistered<AuthSessionManager>()) {
    getIt.registerSingleton<AuthSessionManager>(sessionManager);
  }
  if (!getIt.isRegistered<ApiService>()) {
    getIt.registerSingleton<ApiService>(
      await ApiService.create(
        prefsHelper,
        tokenStorageService: tokenStorage,
        sessionManager: sessionManager,
      ),
    );
  }
  registerAuthDependencies();
  ensureThemeDependencies(prefs: prefsHelper);
  ensureAttendanceDependencies();
  ensureHomeDependencies();
  ensureLegacyWebsiteDependencies();
  ensureRequestsDependencies();
  ensureTasksDependencies();

  runApp(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: const Serv5HubApp(),
    ),
  );
}
