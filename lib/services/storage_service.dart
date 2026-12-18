import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String darkModeKey = 'app_theme_dark_mode';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  bool loadDarkMode() => _prefs.getBool(darkModeKey) ?? false;

  Future<void> saveDarkMode(bool isDark) async {
    await _prefs.setBool(darkModeKey, isDark);
  }
}
