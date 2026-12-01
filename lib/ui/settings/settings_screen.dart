import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/theme_preference.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_view_model.dart';
import '../core/labels.dart';
import 'language_switch.dart';
import 'settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final user = context.watch<AuthViewModel>().user;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (user != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const ExcludeSemantics(child: Icon(Icons.person)),
              title: Text(user.displayName),
              subtitle: Text(l10n.signedInAs(user.username)),
            ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              l10n.theme,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<ThemePreference>(
            segments: [
              for (final theme in ThemePreference.values)
                ButtonSegment(value: theme, label: Text(theme.labelIn(l10n))),
            ],
            selected: {settings.theme},
            // The default 40 px is below the 48 px minimum tap size
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(0, 48)),
            ),
            onSelectionChanged: (selection) {
              context.read<SettingsViewModel>().setTheme(selection.first);
            },
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              l10n.language,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: LanguageSwitch(),
          ),
          const SizedBox(height: 8),
          Text(l10n.savedOnDevice),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthViewModel>().logout(),
            icon: const Icon(Icons.logout),
            label: Text(l10n.logOut),
          ),
        ],
      ),
    );
  }
}
