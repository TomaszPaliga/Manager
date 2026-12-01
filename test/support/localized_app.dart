import 'package:flutter/material.dart';
import 'package:manager/l10n/app_localizations.dart';

// Every screen reads its texts from AppLocalizations now, so a bare
// MaterialApp isn't enough in widget tests. English unless [locale] is set.
class LocalizedApp extends StatelessWidget {
  const LocalizedApp({super.key, this.home, this.router, this.locale});

  final Widget? home;
  final RouterConfig<Object>? router;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final router = this.router;
    if (router != null) {
      return MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      );
    }
    return MaterialApp(
      home: home,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
