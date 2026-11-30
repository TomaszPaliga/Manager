import '../../domain/models/theme_preference.dart';
import '../services/local_store.dart';

abstract interface class SettingsRepository {
  Future<ThemePreference> loadTheme();

  Future<void> saveTheme(ThemePreference theme);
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
}

// For tests, nothing is saved
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._theme = ThemePreference.system]);

  ThemePreference _theme;

  @override
  Future<ThemePreference> loadTheme() async => _theme;

  @override
  Future<void> saveTheme(ThemePreference theme) async {
    _theme = theme;
  }
}
