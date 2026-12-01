import '../../l10n/app_localizations.dart';

// Plain functions so they can be tested without building the form. They
// return what's wrong, the form turns it into a translated message.
const maxTitleLength = 40;
const maxAmount = 1000000.0;

// Digits with up to 2 decimals, dot or comma
final _amountPattern = RegExp(r'^\d+([.,]\d{1,2})?$');

enum FieldProblem {
  titleRequired,
  titleTooLong,
  amountRequired,
  amountFormat,
  amountNotPositive,
  amountTooLarge,
}

FieldProblem? validateTitle(String? value) {
  final title = value?.trim() ?? '';
  if (title.isEmpty) {
    return FieldProblem.titleRequired;
  }
  if (title.length > maxTitleLength) {
    return FieldProblem.titleTooLong;
  }
  return null;
}

FieldProblem? validateAmount(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return FieldProblem.amountRequired;
  }
  if (!_amountPattern.hasMatch(text)) {
    return FieldProblem.amountFormat;
  }
  final amount = parseAmount(text);
  if (amount == null || amount <= 0) {
    return FieldProblem.amountNotPositive;
  }
  if (amount > maxAmount) {
    return FieldProblem.amountTooLarge;
  }
  return null;
}

extension FieldProblemText on FieldProblem {
  String message(AppLocalizations l10n) => switch (this) {
    FieldProblem.titleRequired => l10n.titleRequired,
    FieldProblem.titleTooLong => l10n.titleTooLong(maxTitleLength),
    FieldProblem.amountRequired => l10n.amountRequired,
    FieldProblem.amountFormat => l10n.amountFormat,
    FieldProblem.amountNotPositive => l10n.amountNotPositive,
    FieldProblem.amountTooLarge => l10n.amountTooLarge,
  };
}

// Polish keyboards give a comma, so accept both
double? parseAmount(String value) {
  return double.tryParse(value.trim().replaceAll(',', '.'));
}
