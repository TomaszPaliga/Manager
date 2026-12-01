import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/budget.dart';
import '../../l10n/app_localizations.dart';
import '../core/category_icons.dart';
import '../core/formatters.dart';
import '../core/labels.dart';
import '../core/widgets/empty_view.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_view.dart';
import '../core/widgets/offline_banner.dart';
import '../transactions/transactions_view_model.dart';
import 'budgets_view_model.dart';

// Limits come from BudgetsViewModel and spending from TransactionsViewModel,
// so a new expense moves the bars right away
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final budgetsVm = context.watch<BudgetsViewModel>();
    final transactionsVm = context.watch<TransactionsViewModel>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgetsTitle)),
      // Needs both loaded, errors go first so Retry is always reachable
      body: switch ((budgetsVm.state, transactionsVm.state)) {
        (BudgetsError(), _) => ErrorView(
          message: l10n.errorLoadBudgets,
          onRetry: budgetsVm.load,
        ),
        (_, TransactionsError()) => ErrorView(
          message: l10n.errorLoadTransactions,
          onRetry: transactionsVm.load,
        ),
        (BudgetsLoading(), _) => const LoadingView(),
        (_, TransactionsLoading()) => const LoadingView(),
        (BudgetsLoaded(:final budgets), TransactionsLoaded())
            when budgets.isEmpty =>
          EmptyView(message: l10n.noBudgets),
        (
          BudgetsLoaded(:final budgets, fromCache: final budgetsCached),
          TransactionsLoaded(fromCache: final transactionsCached),
        ) =>
          OfflineAware(
            offline: budgetsCached || transactionsCached,
            child: RefreshIndicator(
              // Both, since the bars need the limits and the spending
              onRefresh: () =>
                  Future.wait([budgetsVm.load(), transactionsVm.load()]),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: budgets.length,
                itemBuilder: (context, index) {
                  final budget = budgets[index];
                  return _BudgetCard(
                    budget: budget,
                    spent: transactionsVm.spentIn(budget.category),
                  );
                },
              ),
            ),
          ),
      },
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget, required this.spent});

  final Budget budget;
  final double spent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final isOver = spent > budget.limit;
    // min so the bar stops at 100% when you're over the limit
    final progress = budget.limit > 0 ? min(spent / budget.limit, 1.0) : 1.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(child: Icon(budget.category.icon)),
                const SizedBox(width: 8),
                Expanded(child: Text(budget.category.labelIn(l10n))),
              ],
            ),
            const SizedBox(height: 4),
            // Own line, so it doesn't push the name off screen at 200% text
            Text(
              l10n.spentOfLimit(formatMoney(spent), formatMoney(budget.limit)),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              color: isOver ? colors.error : null,
            ),
            if (isOver) ...[
              const SizedBox(height: 8),
              Text(
                l10n.overBy(formatMoney(spent - budget.limit)),
                style: TextStyle(color: colors.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
