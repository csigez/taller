part of 'lock_settings_bloc.dart';

sealed class LockSettingsEvent {
  const LockSettingsEvent();
}

class LockSettingsRequested extends LockSettingsEvent {
  const LockSettingsRequested();
}

/// Enables the lock with a freshly chosen [pin].
class LockEnabled extends LockSettingsEvent {
  final String pin;

  const LockEnabled(this.pin);
}

class LockDisabled extends LockSettingsEvent {
  const LockDisabled();
}

/// Replaces the PIN after verifying [currentPin].
class LockPinChanged extends LockSettingsEvent {
  final String currentPin;
  final String newPin;

  const LockPinChanged({required this.currentPin, required this.newPin});
}
