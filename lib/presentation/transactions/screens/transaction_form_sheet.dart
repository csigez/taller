import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../accounts/account_type_label.dart';
import '../bloc/transaction_bloc.dart';

/// Bottom sheet form used both to record a new transaction and to edit an
/// existing one. Pass [existing] to edit; omit it to create.
///
/// The account/category lists are passed in by the caller (which already has
/// them loaded) instead of re-fetching here — the sheet stays a dumb form.
class TransactionFormSheet extends StatefulWidget {
  final Transaction? existing;
  final List<Account> accounts;
  final List<Category> categories;

  const TransactionFormSheet({
    super.key,
    this.existing,
    required this.accounts,
    required this.categories,
  });

  /// Shows the sheet, wiring it up to the [TransactionBloc] already available
  /// in [context] — needed because [showModalBottomSheet] inserts its
  /// content above the app's root navigator, outside the calling widget's
  /// provider subtree.
  static Future<void> show(
    BuildContext context, {
    Transaction? existing,
    required List<Account> accounts,
    required List<Category> categories,
  }) {
    final bloc = context.read<TransactionBloc>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: TransactionFormSheet(
          existing: existing,
          accounts: accounts,
          categories: categories,
        ),
      ),
    );
  }

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

enum _TransactionKind { expense, income }

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _payeeController;
  late final TextEditingController _memoController;
  String? _accountId;
  String? _categoryId;
  late _TransactionKind _kind;
  late DateTime _date;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amountController = TextEditingController(
      text: existing == null ? '' : existing.amount.abs().toString(),
    );
    _payeeController = TextEditingController(text: existing?.payee ?? '');
    _memoController = TextEditingController(text: existing?.memo ?? '');
    _accountId = existing?.accountId;
    _categoryId = existing?.categoryId;
    _kind = (existing != null && existing.amount > 0)
        ? _TransactionKind.income
        : _TransactionKind.expense;
    final now = DateTime.now();
    _date = existing?.date ?? DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _payeeController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final magnitude = int.parse(_amountController.text.trim());
    final amount =
        _kind == _TransactionKind.expense ? -magnitude : magnitude;
    final transaction = Transaction(
      id: widget.existing?.id ?? const Uuid().v4(),
      accountId: _accountId!,
      categoryId: _categoryId,
      amount: amount,
      date: _date,
      payee: _payeeController.text.trim(),
      memo: _memoController.text.trim(),
      isCleared: widget.existing?.isCleared ?? false,
    );

    if (_isEditing) {
      context.read<TransactionBloc>().add(TransactionUpdated(transaction));
    } else {
      context.read<TransactionBloc>().add(TransactionCreated(transaction));
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing
                    ? context.l10n.editTransaction
                    : context.l10n.newTransaction,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              SegmentedButton<_TransactionKind>(
                segments: [
                  ButtonSegment(
                    value: _TransactionKind.expense,
                    label: Text(context.l10n.expense),
                    icon: const Icon(Icons.remove),
                  ),
                  ButtonSegment(
                    value: _TransactionKind.income,
                    label: Text(context.l10n.income),
                    icon: const Icon(Icons.add),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (selection) =>
                    setState(() => _kind = selection.first),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('transaction-account-picker'),
                initialValue: _accountId,
                decoration: InputDecoration(labelText: context.l10n.accountLabel),
                items: widget.accounts
                    .map(
                      (account) => DropdownMenuItem(
                        value: account.id,
                        child: Text(
                          '${account.name} (${account.type.label(context.l10n)})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? context.l10n.accountRequired : null,
                onChanged: (value) => setState(() => _accountId = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                key: const Key('transaction-category-picker'),
                initialValue: _categoryId,
                decoration: InputDecoration(labelText: context.l10n.categoryLabel),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(context.l10n.uncategorized),
                  ),
                  ...widget.categories.map(
                    (category) => DropdownMenuItem<String?>(
                      value: category.id,
                      child: Text(
                        category.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: context.l10n.amountLabel),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return context.l10n.amountRequired;
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null || parsed <= 0) {
                    return context.l10n.amountMustBePositive;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: InputDecoration(labelText: context.l10n.dateLabel),
                child: InkWell(
                  key: const Key('transaction-date-picker'),
                  onTap: _pickDate,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      MaterialLocalizations.of(context).formatCompactDate(_date),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _payeeController,
                decoration: InputDecoration(
                  labelText: context.l10n.payeeLabel,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _memoController,
                decoration: InputDecoration(
                  labelText: context.l10n.memoOptionalLabel,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing ? context.l10n.save : context.l10n.record),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
