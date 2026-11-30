import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/theme_preference.dart';
import '../auth/auth_view_model.dart';
import 'settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final user = context.watch<AuthViewModel>().user;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (user != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person),
              title: Text(user.displayName),
              subtitle: Text('Signed in as ${user.username}'),
            ),
          const SizedBox(height: 16),
          const Text('Theme', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<ThemePreference>(
            segments: [
              for (final theme in ThemePreference.values)
                ButtonSegment(value: theme, label: Text(theme.label)),
            ],
            selected: {settings.theme},
            onSelectionChanged: (selection) {
              context.read<SettingsViewModel>().setTheme(selection.first);
            },
          ),
          const SizedBox(height: 8),
          const Text('Saved on this device only.'),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthViewModel>().logout(),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
