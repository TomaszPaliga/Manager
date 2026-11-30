import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/auth/auth_view_model.dart';
import 'package:manager/ui/auth/login_screen.dart';
import 'package:manager/ui/transactions/transaction_details_screen.dart';

import '../support/app_harness.dart';
import '../support/stub_repositories.dart';

Finder tab(String label) => find.descendant(
  of: find.byType(NavigationBar),
  matching: find.text(label),
);

void main() {
  testWidgets('a link to a transaction asks for login, then opens it', (
    tester,
  ) async {
    await pumpManagerApp(
      tester,
      auth: AuthViewModel(StubAuthRepository()),
      initialLocation: '/transactions/coffee',
    );
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'demo',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'correct',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionDetailsScreen), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
  });

  testWidgets('each tab keeps its own screen when you switch', (tester) async {
    await pumpManagerApp(
      tester,
      auth: await signedInAuth(),
      initialLocation: '/transactions',
    );

    await tester.tap(find.text('Paycheck'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);

    await tester.tap(tab('Budgets'));
    await tester.pumpAndSettle();
    expect(find.text('No budgets yet.'), findsOneWidget);

    await tester.tap(tab('Transactions'));
    await tester.pumpAndSettle();
    // Still on the details, not back on the list
    expect(find.byType(TransactionDetailsScreen), findsOneWidget);
    expect(find.text('+\$100.00'), findsOneWidget);
  });

  testWidgets('logging out goes back to the login screen', (tester) async {
    await pumpManagerApp(tester, auth: await signedInAuth());
    expect(find.text('Total Balance'), findsOneWidget);

    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
