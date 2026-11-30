import 'package:go_router/go_router.dart';

import 'ui/auth/auth_view_model.dart';
import 'ui/auth/login_screen.dart';
import 'ui/budgets/budgets_screen.dart';
import 'ui/dashboard/dashboard_screen.dart';
import 'ui/home_shell.dart';
import 'ui/settings/settings_screen.dart';
import 'ui/transactions/transaction_details_screen.dart';
import 'ui/transactions/transaction_form_screen.dart';
import 'ui/transactions/transactions_screen.dart';

// Every screen and its URL. Keep the README routes table in sync with this.
GoRouter createRouter(AuthViewModel auth, {String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    // Runs redirect again whenever someone logs in or out
    refreshListenable: auth,
    redirect: (context, state) => authRedirect(auth.isSignedIn, state.uri),
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/dashboard'),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      // One branch per tab, each keeps its own stack when you switch tabs
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
                routes: [
                  // Before :id, otherwise "new" would be read as an id
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const TransactionFormScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => TransactionDetailsScreen(
                      transactionId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => TransactionFormScreen(
                          transactionId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budgets',
                builder: (context, state) => const BudgetsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// Signed out: everything goes to /login, remembering where you wanted to go.
// Signed in: /login sends you on, everything else stays as it is.
String? authRedirect(bool signedIn, Uri location) {
  final atLogin = location.path == '/login';
  if (!signedIn) {
    if (atLogin) {
      return null;
    }
    final target = location.toString();
    if (target == '/' || target == '/dashboard') {
      return '/login';
    }
    return Uri(path: '/login', queryParameters: {'from': target}).toString();
  }
  if (atLogin) {
    final from = location.queryParameters['from'];
    // Only our own paths, so a link can't send you somewhere odd
    if (from != null && from.startsWith('/') && !from.startsWith('/login')) {
      return from;
    }
    return '/dashboard';
  }
  return null;
}
