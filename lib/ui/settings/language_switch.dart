import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/app_language.dart';
import 'settings_view_model.dart';

// EN | PL toggle, in the corner of the login screen and in Settings
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<SettingsViewModel>().language;

    return SegmentedButton<AppLanguage>(
      showSelectedIcon: false,
      // 48 px high, the minimum tap size
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, 48)),
      ),
      segments: [
        for (final option in AppLanguage.values)
          ButtonSegment(
            value: option,
            label: Text(option.shortName),
            // A screen reader says "English" instead of "E N"
            tooltip: option.nativeName,
          ),
      ],
      selected: {language},
      onSelectionChanged: (selection) {
        context.read<SettingsViewModel>().setLanguage(selection.first);
      },
    );
  }
}
