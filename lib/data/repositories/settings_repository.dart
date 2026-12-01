import '../../domain/models/app_language.dart';
import '../../domain/models/theme_preference.dart';
import '../services/local_store.dart';

abstract interface class SettingsRepository {
  Future<ThemePreference> loadTheme();

  Future<void> saveTheme(ThemePreference theme);

  Future<AppLanguage> loadLanguage();

  Future<void> saveLanguage(AppLanguage language);
}

// Settings belong to this device, so they never go to the server
class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._store);

  final LocalStore _store;

  @override
  Future<ThemePreference> loadTheme() async {
    final name = _store.themeName;
    for (final theme in ThemePreference.values) {
      if (theme.name == name) {
        return theme;
      }
    }
    return ThemePreference.system;
  }

  @override
  Future<void> saveTheme(ThemePreference theme) =>
      _store.saveThemeName(theme.name);

  @override
  Future<AppLanguage> loadLanguage() async {
    final code = _store.languageCode;
    for (final language in AppLanguage.values) {
      if (language.code == code) {
        return language;
      }
    }
    // Nothing chosen yet: English
    return AppLanguage.english;
  }

  @override
  Future<void> saveLanguage(AppLanguage language) =>
      _store.saveLanguageCode(language.code);
}

// For tests, nothing is saved
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._theme = ThemePreference.system]);

  ThemePreference _theme;
  AppLanguage _language = AppLanguage.english;

  @override
  Future<ThemePreference> loadTheme() async => _theme;

  @override
  Future<void> saveTheme(ThemePreference theme) async {
    _theme = theme;
  }

  @override
  Future<AppLanguage> loadLanguage() async => _language;

  @override
  Future<void> saveLanguage(AppLanguage language) async {
    _language = language;
  }
}
