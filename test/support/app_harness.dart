import 'package:flutter_test/flutter_test.dart';
import 'package:manager/data/repositories/receipt_repository.dart';
import 'package:manager/data/repositories/settings_repository.dart';
import 'package:manager/data/services/photo_service.dart';
import 'package:manager/domain/models/photo.dart';
import 'package:manager/ui/app.dart';
import 'package:manager/ui/auth/auth_view_model.dart';
import 'package:manager/ui/budgets/budgets_view_model.dart';
import 'package:manager/ui/receipts/receipts_view_model.dart';
import 'package:manager/ui/settings/settings_view_model.dart';
import 'package:manager/ui/transactions/transactions_view_model.dart';
import 'package:provider/provider.dart';

import 'stub_repositories.dart';

// The whole app with the real router, on stub data
Future<void> pumpManagerApp(
  WidgetTester tester, {
  required AuthViewModel auth,
  String initialLocation = '/',
  PhotoResult photo = const PhotoCancelled(),
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => TransactionsViewModel(
            StubTransactionRepository(initial: [paycheck, sampleTransaction()]),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => BudgetsViewModel(StubBudgetRepository())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(InMemorySettingsRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ReceiptsViewModel(
            FakePhotoService(photo),
            InMemoryReceiptRepository(),
          ),
        ),
      ],
      child: ManagerApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

Future<AuthViewModel> signedInAuth() async {
  final auth = AuthViewModel(
    StubAuthRepository(savedUser: StubAuthRepository.user),
  );
  await auth.restoreSession();
  return auth;
}
