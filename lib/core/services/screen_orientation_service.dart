
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ScreenOrientationService {
  ScreenOrientationService._();

  static final ScreenOrientationService instance =
      ScreenOrientationService._();

  Future<void> lockPortrait({required bool isDarkMode}) async {
    try {
      await SystemChrome.setPreferredOrientations(
        const <DeviceOrientation>[
          DeviceOrientation.portraitUp,
        ],
      );

      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: const [
          SystemUiOverlay.top,
          SystemUiOverlay.bottom,
        ],
      );

      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor:
              isDarkMode ? const Color(0xFF121212) : Colors.white,
          statusBarIconBrightness:
              isDarkMode ? Brightness.light : Brightness.dark,
          systemNavigationBarIconBrightness:
              isDarkMode ? Brightness.light : Brightness.dark,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
      );
    } catch (_) {
      // Ignore platform channel errors in headless test environments.
    }
  }
}
