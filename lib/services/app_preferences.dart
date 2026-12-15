import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages ordinary app configurations via [SharedPreferencesAsync]
/// and sensitive user inputs (addresses, filled forms, searches) via [FlutterSecureStorage].
class AppPreferences extends ChangeNotifier {
  AppPreferences._();

  static final AppPreferences instance = AppPreferences._();

  static const String keyLanguage = 'language';
  static const String keyDarkMode = 'dark_mode';
  static const String keyThemeColor = 'theme_color';

  static const String keyDeliveryAddress = 'delivery_address';
  static const String keySavedSearch = 'saved_search';
  static const String keySavedUsernameDraft = 'saved_username_draft';

  static const Map<String, Color> themePalette = {
    'luna': Color(0xFF8D5A63),
    'ocean': Color(0xFF2B5B84),
    'forest': Color(0xFF2E6F5E),
    'plum': Color(0xFF5D4B7A),
  };

  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  String _language = 'fr';
  bool _darkMode = false;
  String _themeColorKey = 'luna';

  String get language => _language;
  bool get isEnglish => _language == 'en';
  bool get darkMode => _darkMode;
  String get themeColorKey => _themeColorKey;
  Color get seedColor => themePalette[_themeColorKey] ?? themePalette['luna']!;

  String text(String fr, String en) => isEnglish ? en : fr;

  Future<void> loadPreferences() async {
    try {
      final savedLang = await prefs.getString(keyLanguage);
      final savedDark = await prefs.getBool(keyDarkMode);
      final savedColor = await prefs.getString(keyThemeColor);

      _language = (savedLang == 'en' || savedLang == 'fr') ? savedLang! : 'fr';
      _darkMode = savedDark ?? false;
      _themeColorKey =
          (savedColor != null && themePalette.containsKey(savedColor))
              ? savedColor
              : 'luna';
      notifyListeners();
    } catch (_) {
      // Keep default values if preferences cannot be read yet.
    }
  }

  Future<void> setLanguage(String lang) async {
    await prefs.setString(keyLanguage, lang);
    _language = lang;
    notifyListeners();
  }

  Future<String?> readLanguage() async {
    return prefs.getString(keyLanguage);
  }

  Future<void> removeLanguage() async {
    await prefs.remove(keyLanguage);
    _language = 'fr';
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    await prefs.setBool(keyDarkMode, enabled);
    _darkMode = enabled;
    notifyListeners();
  }

  Future<void> removeDarkMode() async {
    await prefs.remove(keyDarkMode);
    _darkMode = false;
    notifyListeners();
  }

  Future<void> setThemeColor(String colorKey) async {
    if (!themePalette.containsKey(colorKey)) return;
    await prefs.setString(keyThemeColor, colorKey);
    _themeColorKey = colorKey;
    notifyListeners();
  }

  Future<void> removeThemeColor() async {
    await prefs.remove(keyThemeColor);
    _themeColorKey = 'luna';
    notifyListeners();
  }

  Future<void> removeAllPreferences() async {
    await prefs.remove(keyLanguage);
    await prefs.remove(keyDarkMode);
    await prefs.remove(keyThemeColor);
    _language = 'fr';
    _darkMode = false;
    _themeColorKey = 'luna';
    notifyListeners();
  }

  // ── Secure storage for sensitive filled forms and searches ──
  Future<void> saveDeliveryAddress(String address) async {
    await storage.write(key: keyDeliveryAddress, value: address);
  }

  Future<String?> readDeliveryAddress() async {
    return storage.read(key: keyDeliveryAddress);
  }

  Future<void> deleteDeliveryAddress() async {
    await storage.delete(key: keyDeliveryAddress);
  }

  Future<void> saveSearch(String query) async {
    await storage.write(key: keySavedSearch, value: query);
  }

  Future<String?> readSavedSearch() async {
    return storage.read(key: keySavedSearch);
  }

  Future<void> deleteSavedSearch() async {
    await storage.delete(key: keySavedSearch);
  }

  Future<void> saveUsernameDraft(String username) async {
    await storage.write(key: keySavedUsernameDraft, value: username);
  }

  Future<String?> readUsernameDraft() async {
    return storage.read(key: keySavedUsernameDraft);
  }

  Future<void> deleteUsernameDraft() async {
    await storage.delete(key: keySavedUsernameDraft);
  }
}
