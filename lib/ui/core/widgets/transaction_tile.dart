import 'package:flutter/material.dart';

import '../../../domain/models/transaction.dart';
import '../category_icons.dart';
import '../formatters.dart';
import '../labels.dart';

// One row, used on the dashboard and on the transactions list
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final Transaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    return ListTile(
      // The title and amount are read out, the category icon would only
      // add noise for a screen reader
      leading: ExcludeSemantics(child: Icon(transaction.category.icon)),
      title: Text(transaction.title),
      subtitle: Text(formatDate(transaction.date)),
      trailing: Text(
        formatSignedMoney(transaction.signedAmount),
        style: TextStyle(
          color: isIncome ? incomeColor(context) : expenseColor(context),
        ),
      ),
      onTap: onTap,
    );
  }
}
