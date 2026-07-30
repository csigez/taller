import 'package:flutter/material.dart';

import '../../../core/l10n/l10n_extension.dart';

/// The values collected by [PinFormSheet]. [currentPin] is only set when the
/// sheet was opened with `askCurrentPin: true`.
class PinFormResult {
  final String? currentPin;
  final String newPin;

  const PinFormResult({this.currentPin, required this.newPin});
}

/// Bottom sheet asking for a new PIN (and optionally the current one).
/// Format validation happens here; verifying the current PIN is the
/// [LockSettingsBloc]'s job.
class PinFormSheet extends StatefulWidget {
  final bool askCurrentPin;

  const PinFormSheet({super.key, required this.askCurrentPin});

  static Future<PinFormResult?> show(
    BuildContext context, {
    required bool askCurrentPin,
  }) {
    return showModalBottomSheet<PinFormResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PinFormSheet(askCurrentPin: askCurrentPin),
    );
  }

  @override
  State<PinFormSheet> createState() => _PinFormSheetState();
}

class _PinFormSheetState extends State<PinFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  static final _pinPattern = RegExp(r'^\d{4,6}$');

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      PinFormResult(
        currentPin:
            widget.askCurrentPin ? _currentPinController.text.trim() : null,
        newPin: _newPinController.text.trim(),
      ),
    );
  }

  String? _validatePinFormat(String? value) {
    final pin = value?.trim() ?? '';
    return _pinPattern.hasMatch(pin) ? null : context.l10n.pinInvalidFormat;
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
              widget.askCurrentPin
                  ? context.l10n.changePin
                  : context.l10n.setPinTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (widget.askCurrentPin) ...[
              TextFormField(
                key: const Key('current-pin-input'),
                controller: _currentPinController,
                decoration: InputDecoration(
                  labelText: context.l10n.currentPinLabel,
                ),
                keyboardType: TextInputType.number,
                obscureText: true,
                validator: _validatePinFormat,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              key: const Key('new-pin-input'),
              controller: _newPinController,
              decoration: InputDecoration(labelText: context.l10n.newPinLabel),
              keyboardType: TextInputType.number,
              obscureText: true,
              validator: _validatePinFormat,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('confirm-pin-input'),
              controller: _confirmPinController,
              decoration: InputDecoration(
                labelText: context.l10n.confirmPinLabel,
              ),
              keyboardType: TextInputType.number,
              obscureText: true,
              validator: (value) =>
                  value?.trim() == _newPinController.text.trim()
                      ? null
                      : context.l10n.pinMismatch,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text(context.l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
