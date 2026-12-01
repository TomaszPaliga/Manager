import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_view_model.dart';
import '../core/formatters.dart';
import '../core/labels.dart';
import '../core/widgets/empty_view.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_view.dart';
import '../core/widgets/offline_banner.dart';
import '../core/widgets/transaction_tile.dart';
import '../transactions/transactions_view_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch rebuilds this screen when the view model changes
    final vm = context.watch<TransactionsViewModel>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/dashboard/settings'),
          ),
          IconButton(
            tooltip: l10n.logOut,
            icon: const Icon(Icons.logout),
            // read, not watch, because this is a callback
            onPressed: () => context.read<AuthViewModel>().logout(),
          ),
        ],
      ),
      body: switch (vm.state) {
        TransactionsLoading() => const LoadingView(),
        TransactionsError() => ErrorView(
          message: l10n.errorLoadTransactions,
          onRetry: vm.load,
        ),
        TransactionsLoaded(:final transactions) when transactions.isEmpty =>
          EmptyView(message: l10n.noTransactions),
        TransactionsLoaded(:final fromCache) => OfflineAware(
          offline: fromCache,
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: _DashboardContent(vm: vm),
          ),
        ),
      },
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.vm});

  final TransactionsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // 1. Total Balance Section
        Text(
          l10n.totalBalance,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20),
        ),
        Text(
          formatMoney(vm.balance),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        // 2. Income and expenses side by side
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: l10n.income,
                amount: vm.totalIncome,
                color: incomeColor(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: l10n.expenses,
                amount: vm.totalExpenses,
                color: expenseColor(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // 3. Recent Transactions
        Semantics(
          header: true,
          child: Text(
            l10n.recentTransactions,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        // Only the last 5, the rest is on the Transactions tab
        for (final transaction in vm.recent())
          TransactionTile(
            transaction: transaction,
            // Switches to the Transactions tab with this one open
            onTap: () => context.go('/transactions/${transaction.id}'),
          ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label),
            const SizedBox(height: 4),
            Text(
              formatMoney(amount),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
