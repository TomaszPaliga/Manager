import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/api_auth_repository.dart';
import 'data/repositories/api_budget_repository.dart';
import 'data/repositories/api_transaction_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/budget_repository.dart';
import 'data/repositories/fake_auth_repository.dart';
import 'data/repositories/fake_budget_repository.dart';
import 'data/repositories/fake_transaction_repository.dart';
import 'data/repositories/receipt_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/services/image_picker_photo_service.dart';
import 'data/services/local_store.dart';
import 'data/services/manager_api.dart';
import 'data/services/token_store.dart';
import 'ui/app.dart';
import 'ui/auth/auth_view_model.dart';
import 'ui/budgets/budgets_view_model.dart';
import 'ui/receipts/receipts_view_model.dart';
import 'ui/settings/settings_view_model.dart';
import 'ui/transactions/transactions_view_model.dart';


const _apiUrl = String.fromEnvironment(
  'MANAGER_API',
  defaultValue: 'http://127.0.0.1:8080',
);

const _useFakeData = bool.fromEnvironment('FAKE_DATA');


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = LocalStore(prefs);

  final AuthRepository authRepository;
  final TransactionRepository transactionRepository;
  final BudgetRepository budgetRepository;
  final ReceiptRepository receiptRepository;
  ManagerApi? api;

  if (_useFakeData) {
    authRepository = FakeAuthRepository(failureRate: 0.1);
    transactionRepository = FakeTransactionRepository(failureRate: 0.2);
    budgetRepository = FakeBudgetRepository(failureRate: 0.2);
    receiptRepository = InMemoryReceiptRepository();
  } else {
    final tokens = SecureTokenStore();
    api = ManagerApi(http.Client(), baseUrl: _apiUrl, tokenStore: tokens);
    authRepository = ApiAuthRepository(api: api, tokens: tokens, store: store);
    transactionRepository = ApiTransactionRepository(api: api, store: store);
    budgetRepository = ApiBudgetRepository(api: api, store: store);
    receiptRepository = ApiReceiptRepository(api: api);
  }

  final auth = AuthViewModel(authRepository);
  final transactions = TransactionsViewModel(transactionRepository);
  final budgets = BudgetsViewModel(budgetRepository);
  final settings = SettingsViewModel(LocalSettingsRepository(store));


  await settings.load();
  final receipts = ReceiptsViewModel(
    ImagePickerPhotoService(),
    receiptRepository,
  );


  api?.onUnauthorized = auth.sessionExpired;
  await auth.restoreSession();
  _loadDataWhenSignedIn(auth, transactions, budgets, receipts);

  runApp(
    MultiProvider(
      providers: [
        // Created above, because main needs them for the wiring too
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: transactions),
        ChangeNotifierProvider.value(value: budgets),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: receipts),
      ],
      child: const ManagerApp(),
    ),
  );
}


void _loadDataWhenSignedIn(
  AuthViewModel auth,
  TransactionsViewModel transactions,
  BudgetsViewModel budgets,
  ReceiptsViewModel receipts,
) {
  var wasSignedIn = false;
  void sync() {
    if (auth.isSignedIn && !wasSignedIn) {
      transactions.load();
      budgets.load();
    } else if (!auth.isSignedIn && wasSignedIn) {
      transactions.clear();
      budgets.clear();
      receipts.clear();
    }
    wasSignedIn = auth.isSignedIn;
  }

  auth.addListener(sync);
  sync();
}
