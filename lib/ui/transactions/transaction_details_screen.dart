import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/models/transaction.dart';
import '../core/category_icons.dart';
import '../core/formatters.dart';
import '../core/widgets/empty_view.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_view.dart';
import '../core/widgets/offline_banner.dart';
import 'transactions_view_model.dart';

// Gets only the id (from the URL /transactions/:id) and reads the transaction
// from the view model. That's why a browser reload or a link straight to this
// page still works, and why an edit shows up here right away.
class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key, required this.transactionId});

  final String transactionId;

  Future<void> _confirmDelete(BuildContext context) async {
    // Grab these before the await, context shouldn't be used after it
    final vm = context.read<TransactionsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this transaction?'),
        actions: [
          // A dialog isn't a route in router.dart, so Navigator.pop is right
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    // Back to the list first, delete() updates it right away
    router.go('/transactions');
    final deleted = await vm.delete(transactionId);
    if (!deleted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not delete the transaction.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionsViewModel>();
    // Can be null if it was deleted in the meantime
    final transaction = vm.transactionById(transactionId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction'),
        actions: [
          if (transaction != null) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit),
              onPressed: () =>
                  context.go('/transactions/$transactionId/edit'),
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ],
      ),
      body: switch (vm.state) {
        TransactionsLoading() => const LoadingView(),
        TransactionsError(:final message) => ErrorView(
          message: message,
          onRetry: vm.load,
        ),
        TransactionsLoaded(:final fromCache) =>
          transaction == null
              ? const EmptyView(message: 'This transaction no longer exists.')
              : OfflineAware(
                  offline: fromCache,
                  child: _TransactionDetails(transaction: transaction),
                ),
      },
    );
  }
}

class _TransactionDetails extends StatelessWidget {
  const _TransactionDetails({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final note = transaction.note;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          formatSignedMoney(transaction.signedAmount),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: isIncome ? Colors.green : Colors.red,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          transaction.title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 16),
        ListTile(
          leading: Icon(transaction.category.icon),
          title: const Text('Category'),
          subtitle: Text(transaction.category.label),
        ),
        ListTile(
          leading: const Icon(Icons.calendar_today),
          title: const Text('Date'),
          subtitle: Text(formatDate(transaction.date)),
        ),
        ListTile(
          leading: const Icon(Icons.swap_vert),
          title: const Text('Type'),
          subtitle: Text(isIncome ? 'Income' : 'Expense'),
        ),
        if (note != null)
          ListTile(
            leading: const Icon(Icons.notes),
            title: const Text('Note'),
            subtitle: Text(note),
          ),
      ],
    );
  }
}
