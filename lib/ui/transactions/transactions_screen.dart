import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionsTitle)),
      // No add button while loading or on the error screen
      floatingActionButton: vm.state is TransactionsLoaded
          ? FloatingActionButton(
              tooltip: l10n.addTransaction,
              onPressed: () => context.go('/transactions/new'),
              child: const Icon(Icons.add),
            )
          : null,
      body: switch (vm.state) {
        TransactionsLoading() => const LoadingView(),
        TransactionsError() => ErrorView(
          message: l10n.errorLoadTransactions,
          onRetry: vm.load,
        ),
        // Order matters, the empty check has to come before the normal list
        TransactionsLoaded(:final transactions) when transactions.isEmpty =>
          EmptyView(message: l10n.noTransactionsHint),
        TransactionsLoaded(:final transactions, :final fromCache) =>
          OfflineAware(
            offline: fromCache,
            child: RefreshIndicator(
              onRefresh: vm.load,
              child: ListView.builder(
                // One extra row on top with the count
                itemCount: transactions.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(l10n.transactionCount(transactions.length)),
                    );
                  }
                  final transaction = transactions[index - 1];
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
