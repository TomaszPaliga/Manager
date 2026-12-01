import 'package:flutter_test/flutter_test.dart';
import 'package:manager/ui/core/widgets/offline_banner.dart';
import 'package:manager/ui/transactions/transactions_screen.dart';
import 'package:manager/ui/transactions/transactions_view_model.dart';
import 'package:provider/provider.dart';

import '../support/localized_app.dart';
import '../support/stub_repositories.dart';

Future<void> pumpList(WidgetTester tester, {required bool fromCache}) async {
  final vm = TransactionsViewModel(
    StubTransactionRepository(initial: [paycheck], fromCache: fromCache),
  )..load();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: vm,
      child: const LocalizedApp(home: TransactionsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('saved data shows the offline banner', (tester) async {
    await pumpList(tester, fromCache: true);

    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.text('Paycheck'), findsOneWidget);
  });

  testWidgets('fresh data shows no banner', (tester) async {
    await pumpList(tester, fromCache: false);

    expect(find.byType(OfflineBanner), findsNothing);
  });
}
