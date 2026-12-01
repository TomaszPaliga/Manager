import 'package:flutter/material.dart';

import '../../domain/models/theme_preference.dart';
import '../../domain/models/transaction.dart';
import '../../l10n/app_localizations.dart';

// The enums in domain/ keep their English labels for logs and tests,
// everything the user sees goes through these
extension CategoryLabel on TransactionCategory {
  String labelIn(AppLocalizations l10n) => switch (this) {
    TransactionCategory.salary => l10n.categorySalary,
    TransactionCategory.groceries => l10n.categoryGroceries,
    TransactionCategory.eatingOut => l10n.categoryEatingOut,
    TransactionCategory.transport => l10n.categoryTransport,
    TransactionCategory.subscriptions => l10n.categorySubscriptions,
    TransactionCategory.health => l10n.categoryHealth,
    TransactionCategory.shopping => l10n.categoryShopping,
    TransactionCategory.bills => l10n.categoryBills,
    TransactionCategory.pets => l10n.categoryPets,
    TransactionCategory.entertainment => l10n.categoryEntertainment,
    TransactionCategory.other => l10n.categoryOther,
  };
}

extension ThemePreferenceLabel on ThemePreference {
  String labelIn(AppLocalizations l10n) => switch (this) {
    ThemePreference.system => l10n.themeSystem,
    ThemePreference.light => l10n.themeLight,
    ThemePreference.dark => l10n.themeDark,
  };
}

// Plain Colors.green / Colors.red failed the contrast check on a light
// background, these darker shades pass. Dark mode gets lighter ones.
Color incomeColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Colors.green.shade300
    : Colors.green.shade800;

Color expenseColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Colors.red.shade300
    : Colors.red.shade800;
