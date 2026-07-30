part of 'lock_bloc.dart';

sealed class LockEvent {
  const LockEvent();
}

/// Initial check on app start: is the lock enabled at all?
class LockStatusRequested extends LockEvent {
  const LockStatusRequested();
}

/// The app came back from the background — re-lock if the lock is enabled.
class AppReturnedToForeground extends LockEvent {
  const AppReturnedToForeground();
}

class BiometricUnlockRequested extends LockEvent {
  final String localizedReason;

  const BiometricUnlockRequested(this.localizedReason);
}

class PinUnlockSubmitted extends LockEvent {
  final String pin;

  const PinUnlockSubmitted(this.pin);
}
