import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final pl = lookupAppLocalizations(const Locale('pl'));

  test('English has two plural forms', () {
    expect(en.transactionCount(1), '1 transaction');
    expect(en.transactionCount(5), '5 transactions');
  });

  // Polish needs three: 1 transakcja, 2-4 transakcje, 5+ transakcji
  test('Polish uses the right plural form', () {
    expect(pl.transactionCount(1), '1 transakcja');
    expect(pl.transactionCount(3), '3 transakcje');
    expect(pl.transactionCount(5), '5 transakcji');
    expect(pl.transactionCount(22), '22 transakcje');
  });
}
