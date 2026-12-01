import 'package:flutter_test/flutter_test.dart';
import 'package:manager/data/repositories/settings_repository.dart';
import 'package:manager/data/services/local_store.dart';
import 'package:manager/domain/models/app_language.dart';
import 'package:manager/domain/models/theme_preference.dart';
import 'package:manager/ui/settings/settings_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // shared_preferences is a plugin, this sets up the test version of it
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the theme is remembered after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = SettingsViewModel(LocalSettingsRepository(LocalStore(prefs)));
    await first.setTheme(ThemePreference.dark);

    // A new view model on the same storage is like opening the app again
    final second = SettingsViewModel(
      LocalSettingsRepository(LocalStore(prefs)),
    );
    await second.load();

    expect(second.theme, ThemePreference.dark);
  });

  test('the chosen language is remembered after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = SettingsViewModel(LocalSettingsRepository(LocalStore(prefs)));
    await first.setLanguage(AppLanguage.polish);

    final second = SettingsViewModel(
      LocalSettingsRepository(LocalStore(prefs)),
    );
    await second.load();

    expect(second.language, AppLanguage.polish);
  });

  test('the app is in English until the user picks Polish', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final vm = SettingsViewModel(LocalSettingsRepository(LocalStore(prefs)));

    await vm.load();

    expect(vm.language, AppLanguage.english);
  });

  test('nothing saved yet means the system theme', () async {
    final vm = SettingsViewModel(InMemorySettingsRepository());

    await vm.load();

    expect(vm.theme, ThemePreference.system);
  });
}
