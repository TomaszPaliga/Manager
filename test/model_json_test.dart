import 'package:flutter_test/flutter_test.dart';
import 'package:manager/domain/models/budget.dart';
import 'package:manager/domain/models/transaction.dart';

import 'support/stub_repositories.dart';

void main() {
  test('a transaction survives toJson and fromJson', () {
    final original = sampleTransaction().copyWith(note: 'With Ola');

    expect(Transaction.fromJson(original.toJson()), original);
  });

  test('a whole number amount is read as a double', () {
    final json = {...paycheck.toJson(), 'amount': 100};

    expect(Transaction.fromJson(json).amount, 100.0);
  });

  test('a missing field is a FormatException, not a crash', () {
    final json = paycheck.toJson()..remove('title');

    expect(() => Transaction.fromJson(json), throwsFormatException);
  });

  test('an unknown category is a FormatException', () {
    final json = {'id': 'b', 'category': 'yachts', 'limit': 10};

    expect(() => Budget.fromJson(json), throwsFormatException);
  });
}
