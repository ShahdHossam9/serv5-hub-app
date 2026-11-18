import 'package:serv5_hub/core/utils/constants/storage_keys.dart';
import 'package:serv5_hub/core/utils/shared_prefrences_helper.dart';

import 'app_theme_mode.dart';

/// Reads and persists the appearance preference with the app's existing
/// SharedPreferences architecture.
class ThemeService {
  const ThemeService(this._prefs);

  final SharedPrefsHelper _prefs;

  AppThemeMode read() =>
      AppThemeModeX.fromStorage(_prefs.getString(StorageKeys.themeMode));

  Future<void> save(AppThemeMode mode) =>
      _prefs.setString(StorageKeys.themeMode, mode.storageValue);
}
