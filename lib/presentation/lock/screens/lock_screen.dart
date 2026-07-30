import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../bloc/lock_bloc.dart';

/// Full-screen lock UI: biometric unlock button (when available) with a
/// PIN fallback field. Rendered by [AppLockGate] instead of the app while
/// the [LockBloc] state is [Locked].
class LockScreen extends StatefulWidget {
  final Locked lockState;

  const LockScreen({super.key, required this.lockState});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Offer biometrics right away on entry — one less tap for the user.
    if (widget.lockState.biometricsAvailable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<LockBloc>().add(
          BiometricUnlockRequested(context.l10n.biometricReason),
        );
      });
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _submitPin() {
    final pin = _pinController.text.trim();
    if (pin.isEmpty) return;
    _pinController.clear();
    context.read<LockBloc>().add(PinUnlockSubmitted(pin));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_outline, size: 56),
              const SizedBox(height: 16),
              Text(
                context.l10n.lockScreenTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              TextField(
                key: const Key('lock-pin-input'),
                controller: _pinController,
                decoration: InputDecoration(
                  labelText: context.l10n.pinLabel,
                  errorText: widget.lockState.pinFailed
                      ? context.l10n.pinIncorrect
                      : null,
                ),
                keyboardType: TextInputType.number,
                obscureText: true,
                onSubmitted: (_) => _submitPin(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submitPin,
                child: Text(context.l10n.unlock),
              ),
              if (widget.lockState.biometricsAvailable) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  icon: const Icon(Icons.fingerprint),
                  label: Text(context.l10n.unlockWithBiometrics),
                  onPressed: () => context.read<LockBloc>().add(
                    BiometricUnlockRequested(context.l10n.biometricReason),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
