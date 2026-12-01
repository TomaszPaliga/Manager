import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/models/transaction.dart';
import '../../l10n/app_localizations.dart';
import '../core/category_icons.dart';
import '../core/formatters.dart';
import '../core/labels.dart';
import '../core/widgets/empty_view.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_view.dart';
import '../core/widgets/offline_banner.dart';
import '../receipts/receipt_section.dart';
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
    final l10n = AppLocalizations.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteQuestion),
        actions: [
          // A dialog isn't a route in router.dart, so Navigator.pop is right
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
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
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorDelete)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionsViewModel>();
    final l10n = AppLocalizations.of(context);
    // Can be null if it was deleted in the meantime
    final transaction = vm.transactionById(transactionId);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionTitle),
        actions: [
          if (transaction != null) ...[
            IconButton(
              tooltip: l10n.edit,
              icon: const Icon(Icons.edit),
              onPressed: () =>
                  context.go('/transactions/$transactionId/edit'),
            ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ],
      ),
      body: switch (vm.state) {
        TransactionsLoading() => const LoadingView(),
        TransactionsError() => ErrorView(
          message: l10n.errorLoadTransactions,
          onRetry: vm.load,
        ),
        TransactionsLoaded(:final fromCache) =>
          transaction == null
              ? EmptyView(message: l10n.transactionGone)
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
    final l10n = AppLocalizations.of(context);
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
            color: isIncome ? incomeColor(context) : expenseColor(context),
          ),
        ),
        const SizedBox(height: 8),
        // Screen readers can jump straight to this heading
        Semantics(
          header: true,
          child: Text(
            transaction.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        const SizedBox(height: 16),
        ListTile(
          leading: ExcludeSemantics(child: Icon(transaction.category.icon)),
          title: Text(l10n.category),
          subtitle: Text(transaction.category.labelIn(l10n)),
        ),
        ListTile(
          leading: const ExcludeSemantics(child: Icon(Icons.calendar_today)),
          title: Text(l10n.date),
          subtitle: Text(formatDate(transaction.date)),
        ),
        ListTile(
          leading: const ExcludeSemantics(child: Icon(Icons.swap_vert)),
          title: Text(l10n.type),
          subtitle: Text(isIncome ? l10n.income : l10n.expense),
        ),
        if (note != null)
          ListTile(
            leading: const ExcludeSemantics(child: Icon(Icons.notes)),
            title: Text(l10n.note),
            subtitle: Text(note),
          ),
        const SizedBox(height: 16),
        ReceiptSection(
          transactionId: transaction.id,
          transactionTitle: transaction.title,
        ),
      ],
    );
  }
}
