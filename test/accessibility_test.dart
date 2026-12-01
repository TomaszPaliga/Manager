import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manager/data/repositories/settings_repository.dart';
import 'package:manager/ui/auth/auth_view_model.dart';
import 'package:manager/ui/auth/login_screen.dart';
import 'package:manager/ui/dashboard/dashboard_screen.dart';
import 'package:manager/ui/settings/settings_view_model.dart';
import 'package:manager/ui/transactions/transactions_screen.dart';
import 'package:manager/ui/transactions/transactions_view_model.dart';
import 'package:provider/provider.dart';

import 'support/localized_app.dart';
import 'support/stub_repositories.dart';

// Same checks for every screen: 48x48 tap targets, every tappable thing has
// a label for the screen reader, and readable text contrast
Future<void> expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

Future<void> pumpWithTransactions(
  WidgetTester tester,
  Widget screen, {
  double textScale = 1,
}) async {
  // Same as changing the font size in the phone settings
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final vm = TransactionsViewModel(
    StubTransactionRepository(initial: [paycheck, sampleTransaction()]),
  )..load();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: vm,
      child: LocalizedApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
}

// The login screen needs auth and settings (for the EN / PL switch)
Widget loginWith({Locale? locale}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(StubAuthRepository()),
      ),
      ChangeNotifierProvider(
        create: (_) => SettingsViewModel(InMemorySettingsRepository()),
      ),
    ],
    child: LocalizedApp(home: const LoginScreen(), locale: locale),
  );
}

void main() {
  testWidgets('login screen meets the accessibility guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(loginWith());

    await expectGuidelines(tester);
    semantics.dispose();
  });

  testWidgets('transaction list meets the accessibility guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpWithTransactions(tester, const TransactionsScreen());

    await expectGuidelines(tester);
    semantics.dispose();
  });

  testWidgets('dashboard works at 200% text size', (tester) async {
    await pumpWithTransactions(
      tester,
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(StubAuthRepository()),
        child: const DashboardScreen(),
      ),
      textScale: 2,
    );

    // An overflow would show up here as an exception
    expect(tester.takeException(), isNull);
    expect(find.text('Total Balance'), findsOneWidget);
  });

  testWidgets('transaction list works at 200% text size', (tester) async {
    await pumpWithTransactions(
      tester,
      const TransactionsScreen(),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Paycheck'), findsOneWidget);
  });

  testWidgets('the app speaks Polish', (tester) async {
    await tester.pumpWidget(loginWith(locale: const Locale('pl')));
    await tester.pumpAndSettle();

    expect(find.text('Zaloguj się'), findsOneWidget);
    expect(find.text('Witaj w Managerze!'), findsOneWidget);
  });
}
