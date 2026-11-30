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
import 'data/repositories/settings_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/services/local_store.dart';
import 'data/services/manager_api.dart';
import 'data/services/token_store.dart';
import 'ui/app.dart';
import 'ui/auth/auth_view_model.dart';
import 'ui/budgets/budgets_view_model.dart';
import 'ui/settings/settings_view_model.dart';
import 'ui/transactions/transactions_view_model.dart';

// The server address is not in the code, pass it when running, e.g. on the
// Android emulator: --dart-define=MANAGER_API=http://10.0.2.2:8080
const _apiUrl = String.fromEnvironment(
  'MANAGER_API',
  defaultValue: 'http://127.0.0.1:8080',
);
// --dart-define=FAKE_DATA=true runs without the server, like in Lab 2
const _useFakeData = bool.fromEnvironment('FAKE_DATA');

// The only file that knows which repositories are real and which are fake
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = LocalStore(prefs);

  final AuthRepository authRepository;
  final TransactionRepository transactionRepository;
  final BudgetRepository budgetRepository;
  ManagerApi? api;

  if (_useFakeData) {
    authRepository = FakeAuthRepository(failureRate: 0.1);
    transactionRepository = FakeTransactionRepository(failureRate: 0.2);
    budgetRepository = FakeBudgetRepository(failureRate: 0.2);
  } else {
    final tokens = SecureTokenStore();
    api = ManagerApi(http.Client(), baseUrl: _apiUrl, tokenStore: tokens);
    authRepository = ApiAuthRepository(api: api, tokens: tokens, store: store);
    transactionRepository = ApiTransactionRepository(api: api, store: store);
    budgetRepository = ApiBudgetRepository(api: api, store: store);
  }

  final auth = AuthViewModel(authRepository);
  final transactions = TransactionsViewModel(transactionRepository);
  final budgets = BudgetsViewModel(budgetRepository);
  final settings = SettingsViewModel(LocalSettingsRepository(store))..load();

  // Server said our token is no longer valid -> back to the login screen
  api?.onUnauthorized = auth.sessionExpired;
  await auth.restoreSession();
  _loadDataWhenSignedIn(auth, transactions, budgets);

  runApp(
    MultiProvider(
      providers: [
        // Created above, because main needs them for the wiring too
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: transactions),
        ChangeNotifierProvider.value(value: budgets),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const ManagerApp(),
    ),
  );
}

// Data needs a token now, so it can't load at startup like in Lab 2.
// Load after login, clear after logout.
void _loadDataWhenSignedIn(
  AuthViewModel auth,
  TransactionsViewModel transactions,
  BudgetsViewModel budgets,
) {
  var wasSignedIn = false;
  void sync() {
    if (auth.isSignedIn && !wasSignedIn) {
      transactions.load();
      budgets.load();
    } else if (!auth.isSignedIn && wasSignedIn) {
      transactions.clear();
      budgets.clear();
    }
    wasSignedIn = auth.isSignedIn;
  }

  auth.addListener(sync);
  sync();
}
