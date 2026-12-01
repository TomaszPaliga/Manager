import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/models/transaction.dart';
import '../../l10n/app_localizations.dart';
import '../core/formatters.dart';
import '../core/labels.dart';
import '../core/widgets/empty_view.dart';
import '../core/widgets/error_view.dart';
import '../core/widgets/loading_view.dart';
import 'transaction_validators.dart';
import 'transactions_view_model.dart';

// Same screen for adding and editing, transactionId is null when adding
class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key, this.transactionId});

  final String? transactionId;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  // Local form state, setState is fine because it's not app data
  Transaction? _existing;
  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.other;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.transactionId;
    if (id == null) {
      return;
    }
    // Editing, so fill in the form with the current values
    final existing = context.read<TransactionsViewModel>().transactionById(id);
    if (existing != null) {
      _fill(existing);
    }
  }

  void _fill(Transaction existing) {
    _existing = existing;
    _titleController.text = existing.title;
    _amountController.text = existing.amount.toStringAsFixed(2);
    _noteController.text = existing.note ?? '';
    _type = existing.type;
    _category = existing.category;
    _date = existing.date;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    // Same as in details, get these before the await
    final vm = context.read<TransactionsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = AppLocalizations.of(context);

    final existing = _existing;
    final note = _noteController.text.trim();
    final transaction = Transaction(
      // Empty id for a new one, the repository sets it
      id: existing?.id ?? '',
      title: _titleController.text.trim(),
      amount: parseAmount(_amountController.text)!,
      type: _type,
      category: _category,
      date: _date,
      note: note.isEmpty ? null : note,
    );

    setState(() => _saving = true);
    final saved = existing == null
        ? await vm.add(transaction)
        : await vm.update(transaction);
    // The user could have left the screen while this was saving
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);

    if (saved) {
      // After a reload there may be nothing to go back to
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/transactions');
      }
    } else {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorSave)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.transactionId;
    if (id != null && _existing == null) {
      // Opened from the URL before the data arrived (e.g. browser reload
      // on /transactions/x/edit). Wait for it instead of showing an empty
      // form, which would save a new transaction instead of editing.
      final vm = context.watch<TransactionsViewModel>();
      final existing = vm.transactionById(id);
      if (existing == null) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.editTransaction)),
          body: switch (vm.state) {
            TransactionsLoading() => const LoadingView(),
            TransactionsError() => ErrorView(
              message: l10n.errorLoadTransactions,
              onRetry: vm.load,
            ),
            TransactionsLoaded() => EmptyView(message: l10n.transactionGone),
          },
        );
      }
      _fill(existing);
    }

    final isEditing = _existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editTransaction : l10n.newTransaction),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: l10n.title),
                textInputAction: TextInputAction.next,
                validator: (value) => validateTitle(value)?.message(l10n),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: l10n.amount),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                validator: (value) => validateAmount(value)?.message(l10n),
              ),
              const SizedBox(height: 16),
              SegmentedButton<TransactionType>(
                segments: [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text(l10n.expense),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text(l10n.income),
                  ),
                ],
                selected: {_type},
                // The default 40 px is below the 48 px minimum tap size
                style: const ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(Size(0, 48)),
                ),
                onSelectionChanged: (selection) {
                  setState(() => _type = selection.first);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TransactionCategory>(
                initialValue: _category,
                decoration: InputDecoration(labelText: l10n.category),
                items: [
                  for (final category in TransactionCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Text(category.labelIn(l10n)),
                    ),
                ],
                onChanged: (category) {
                  if (category != null) {
                    setState(() => _category = category);
                  }
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const ExcludeSemantics(
                  child: Icon(Icons.calendar_today),
                ),
                title: Text(l10n.date),
                subtitle: Text(formatDate(_date)),
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(labelText: l10n.noteOptional),
                maxLines: 2,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
