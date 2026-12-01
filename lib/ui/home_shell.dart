import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';

// The bottom bar around the three tabs. The tabs themselves come from the
// StatefulShellRoute in router.dart, which keeps each tab alive and remembers
// where you were in it (e.g. an open transaction).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          // Tapping the tab you're already on goes back to its first screen
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard),
            label: l10n.dashboardTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long),
            label: l10n.transactionsTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart),
            label: l10n.budgetsTitle,
          ),
        ],
      ),
    );
  }
}
