import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

// Strip on top of a screen when it shows saved data instead of fresh data
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(Icons.cloud_off, color: colors.onTertiaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context).offlineBanner,
                style: TextStyle(color: colors.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Puts the banner above [child] only when [offline] is true
class OfflineAware extends StatelessWidget {
  const OfflineAware({super.key, required this.offline, required this.child});

  final bool offline;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!offline) {
      return child;
    }
    return Column(
      children: [
        const OfflineBanner(),
        Expanded(child: child),
      ],
    );
  }
}
