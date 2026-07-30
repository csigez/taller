import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../domain/entities/account.dart';
import '../account_type_label.dart';
import '../bloc/account_bloc.dart';

/// Bottom sheet form used both to create a new account and to edit an
/// existing one. Pass [existing] to edit; omit it to create.
class AccountFormSheet extends StatefulWidget {
  final Account? existing;

  const AccountFormSheet({super.key, this.existing});

  /// Shows the sheet, wiring it up to the [AccountBloc] already available
  /// in [context] — needed because [showModalBottomSheet] inserts its
  /// content above the app's root navigator, outside the calling widget's
  /// provider subtree.
  static Future<void> show(BuildContext context, {Account? existing}) {
    final bloc = context.read<AccountBloc>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: AccountFormSheet(existing: existing),
      ),
    );
  }

  @override
  State<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<AccountFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late AccountType _type;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _balanceController = TextEditingController(text: '0');
    _type = widget.existing?.type ?? AccountType.checking;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    if (_isEditing) {
      context.read<AccountBloc>().add(
        AccountUpdated(Account(id: widget.existing!.id, name: name, type: _type)),
      );
    } else {
      final openingBalance = int.tryParse(_balanceController.text.trim()) ?? 0;
      context.read<AccountBloc>().add(
        AccountCreated(name: name, type: _type, openingBalance: openingBalance),
      );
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? context.l10n.editAccount : context.l10n.newAccount,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: context.l10n.nameLabel),
              validator: (value) =>
                  (value == null || value.trim().isEmpty)
                      ? context.l10n.nameRequired
                      : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<AccountType>(
              initialValue: _type,
              decoration: InputDecoration(labelText: context.l10n.accountTypeLabel),
              items: AccountType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(type.label(context.l10n)),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _type = value!),
            ),
            if (!_isEditing) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _balanceController,
                decoration: InputDecoration(
                  labelText: context.l10n.openingBalanceLabel,
                ),
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  return int.tryParse(value.trim()) == null
                      ? context.l10n.invalidAmount
                      : null;
                },
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text(_isEditing ? context.l10n.save : context.l10n.create),
            ),
          ],
        ),
      ),
    );
  }
}
