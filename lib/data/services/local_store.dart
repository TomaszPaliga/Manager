import 'package:shared_preferences/shared_preferences.dart';

// Everything we keep on the device except the token.
// The caches hold the raw JSON from the last successful response.
class LocalStore {
  LocalStore(this._prefs);

  static const _transactionsKey = 'cache_transactions';
  static const _budgetsKey = 'cache_budgets';
  static const _userKey = 'signed_in_user';
  static const _themeKey = 'settings_theme';
  static const _languageKey = 'settings_language';

  final SharedPreferences _prefs;

  String? get cachedTransactionsJson => _prefs.getString(_transactionsKey);

  Future<void> saveCachedTransactionsJson(String json) =>
      _prefs.setString(_transactionsKey, json);

  String? get cachedBudgetsJson => _prefs.getString(_budgetsKey);

  Future<void> saveCachedBudgetsJson(String json) =>
      _prefs.setString(_budgetsKey, json);

  String? get savedUserJson => _prefs.getString(_userKey);

  Future<void> saveUserJson(String json) => _prefs.setString(_userKey, json);

  String? get themeName => _prefs.getString(_themeKey);

  Future<void> saveThemeName(String name) => _prefs.setString(_themeKey, name);

  String? get languageCode => _prefs.getString(_languageKey);

  Future<void> saveLanguageCode(String code) =>
      _prefs.setString(_languageKey, code);

  // On logout, so the next person on this device doesn't see our data.
  // The theme and the language stay, they're device settings.
  Future<void> clearUserData() async {
    await _prefs.remove(_transactionsKey);
    await _prefs.remove(_budgetsKey);
    await _prefs.remove(_userKey);
  }
}
