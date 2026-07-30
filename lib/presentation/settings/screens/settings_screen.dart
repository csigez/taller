import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/security/app_lock_service.dart';
import '../bloc/lock_settings_bloc.dart';
import 'pin_form_sheet.dart';

/// Beállítások képernyő — Fázis 1-ben csak az alkalmazászár kezelése.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LockSettingsBloc(context.read<AppLockService>())
        ..add(const LockSettingsRequested()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  Future<void> _enableLock(BuildContext context) async {
    final bloc = context.read<LockSettingsBloc>();
    final pin = await PinFormSheet.show(context, askCurrentPin: false);
    if (pin != null) {
      bloc.add(LockEnabled(pin.newPin));
    }
  }

  Future<void> _changePin(BuildContext context) async {
    final bloc = context.read<LockSettingsBloc>();
    final pin = await PinFormSheet.show(context, askCurrentPin: true);
    if (pin != null) {
      bloc.add(
        LockPinChanged(currentPin: pin.currentPin!, newPin: pin.newPin),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: BlocConsumer<LockSettingsBloc, LockSettingsState>(
        listener: (context, state) {
          if (state is! LockSettingsLoaded) return;
          final message = switch (state.feedback) {
            LockSettingsFeedback.pinSaved => context.l10n.pinSaved,
            LockSettingsFeedback.pinIncorrect => context.l10n.pinIncorrect,
            LockSettingsFeedback.none => null,
          };
          if (message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          }
        },
        builder: (context, state) {
          return switch (state) {
            LockSettingsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            LockSettingsError(:final message) => Center(
              child: Text(context.l10n.errorWithMessage(message)),
            ),
            LockSettingsLoaded(:final enabled) => ListView(
              children: [
                SwitchListTile(
                  key: const Key('app-lock-toggle'),
                  title: Text(context.l10n.appLockToggle),
                  subtitle: Text(context.l10n.appLockToggleSubtitle),
                  value: enabled,
                  onChanged: (value) {
                    if (value) {
                      _enableLock(context);
                    } else {
                      context.read<LockSettingsBloc>().add(
                        const LockDisabled(),
                      );
                    }
                  },
                ),
                if (enabled)
                  ListTile(
                    key: const Key('change-pin-tile'),
                    leading: const Icon(Icons.password),
                    title: Text(context.l10n.changePin),
                    onTap: () => _changePin(context),
                  ),
              ],
            ),
          };
        },
      ),
    );
  }
}
