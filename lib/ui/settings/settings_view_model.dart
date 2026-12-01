import 'package:flutter/foundation.dart';

import '../../data/repositories/settings_repository.dart';
import '../../domain/models/app_language.dart';
import '../../domain/models/theme_preference.dart';

// Local setting, so no loading or error screen: the default shows until the
// saved value is read, which takes a few milliseconds
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repository);

  final SettingsRepository _repository;

  ThemePreference _theme = ThemePreference.system;
  AppLanguage _language = AppLanguage.english;
  bool _disposed = false;

  ThemePreference get theme => _theme;

  AppLanguage get language => _language;

  Future<void> load() async {
    try {
      _theme = await _repository.loadTheme();
      _language = await _repository.loadLanguage();
      _notify();
    } catch (_) {
      // Keep the defaults
    }
  }

  // The whole app switches at once, MaterialApp reads this
  Future<void> setLanguage(AppLanguage language) async {
    _language = language;
    _notify();
    try {
      await _repository.saveLanguage(language);
    } catch (_) {
      // Still applied for this run, just not remembered
    }
  }

  Future<void> setTheme(ThemePreference theme) async {
    _theme = theme;
    _notify();
    try {
      await _repository.saveTheme(theme);
    } catch (_) {
      // Still applied for this run, just not remembered
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
