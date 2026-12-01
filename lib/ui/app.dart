import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../router.dart';
import 'auth/auth_view_model.dart';
import 'core/theme_mode.dart';
import 'settings/settings_view_model.dart';

const _seedColor = Color.fromARGB(255, 0, 255, 42);

class ManagerApp extends StatefulWidget {
  const ManagerApp({super.key, this.initialLocation = '/'});

  // Tests can start on a specific URL
  final String initialLocation;

  @override
  State<ManagerApp> createState() => _ManagerAppState();
}

class _ManagerAppState extends State<ManagerApp> {
  // Created once. A new router on every rebuild would reset the navigation.
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Login gate lives in the router redirect now (was _AuthGate in Lab 2)
    _router = createRouter(
      context.read<AuthViewModel>(),
      initialLocation: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final theme = settings.theme;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // English and Polish from lib/l10n. English unless the user picked
      // Polish with the EN / PL switch (login screen or Settings).
      locale: Locale(settings.language.code),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false, // Removes the debug banner
      routerConfig: _router,
      themeMode: theme.themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
      ),
    );
  }
}
