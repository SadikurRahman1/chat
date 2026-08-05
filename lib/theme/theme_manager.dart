import 'package:minimal_messenger/DI/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager {
  static SharedPreferences _preferences = locator.get();
  static final String themeKey = "theme";

  static Future<void> saveTheme(bool onDark) async {
    await _preferences.setBool(themeKey, onDark);
  }

  static bool readTheme() {
    return _preferences.getBool(themeKey) ?? false;
  }

}
