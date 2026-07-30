import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../domain/entities/category.dart';
import '../bloc/category_bloc.dart';

/// Bottom sheet form used both to create a new category and to edit an
/// existing one. Pass [existing] to edit; omit it to create.
class CategoryFormSheet extends StatefulWidget {
  final Category? existing;

  const CategoryFormSheet({super.key, this.existing});

  /// Shows the sheet, wiring it up to the [CategoryBloc] already available
  /// in [context] — needed because [showModalBottomSheet] inserts its
  /// content above the app's root navigator, outside the calling widget's
  /// provider subtree.
  static Future<void> show(BuildContext context, {Category? existing}) {
    final bloc = context.read<CategoryBloc>();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: CategoryFormSheet(existing: existing),
      ),
    );
  }

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _groupController;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _groupController = TextEditingController(
      text: widget.existing?.groupName ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _groupController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final groupName = _groupController.text.trim();
    final category = Category(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: name,
      groupName: groupName.isEmpty ? null : groupName,
    );

    if (_isEditing) {
      context.read<CategoryBloc>().add(CategoryUpdated(category));
    } else {
      context.read<CategoryBloc>().add(CategoryCreated(category));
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
              _isEditing ? context.l10n.editCategory : context.l10n.newCategory,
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
            TextFormField(
              controller: _groupController,
              decoration: InputDecoration(
                labelText: context.l10n.groupOptionalLabel,
              ),
            ),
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
