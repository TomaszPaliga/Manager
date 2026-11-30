import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/widgets/empty_view.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_view.dart';
import '../core/widgets/offline_banner.dart';
import '../core/widgets/transaction_tile.dart';
import 'transactions_view_model.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      // No add button while loading or on the error screen
      floatingActionButton: vm.state is TransactionsLoaded
          ? FloatingActionButton(
              tooltip: 'Add transaction',
              onPressed: () => context.go('/transactions/new'),
              child: const Icon(Icons.add),
            )
          : null,
      body: switch (vm.state) {
        TransactionsLoading() => const LoadingView(),
        TransactionsError(:final message) => ErrorView(
          message: message,
          onRetry: vm.load,
        ),
        // Order matters, the empty check has to come before the normal list
        TransactionsLoaded(:final transactions) when transactions.isEmpty =>
          const EmptyView(message: 'No transactions yet. Tap + to add one.'),
        TransactionsLoaded(:final transactions, :final fromCache) =>
          OfflineAware(
            offline: fromCache,
            child: RefreshIndicator(
              onRefresh: vm.load,
              child: ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaction = transactions[index];
                  return TransactionTile(
                    transaction: transaction,
                    // Only the id in the URL, details reads the rest from
                    // the view model
                    onTap: () =>
                        context.go('/transactions/${transaction.id}'),
                  );
                },
              ),
            ),
          ),
      },
    );
  }
}
