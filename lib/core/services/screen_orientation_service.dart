import 'package:flutter/services.dart';

/// Centralized service for the application's preferred screen orientation.
class ScreenOrientationService {
  ScreenOrientationService._();

  static final ScreenOrientationService instance = ScreenOrientationService._();

  /// Locks the application to portrait orientation and restores normal system UI.
  Future<void> lockPortrait() async {
    try {
      await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
        DeviceOrientation.portraitUp,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } catch (_) {
      // Ignore platform channel errors in headless test environments.
    }
  }
}
