import 'package:flutter/material.dart';

import '../../domain/models/theme_preference.dart';

// Domain has its own enum so it doesn't need to import Flutter
extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}
