part of 'lock_bloc.dart';

sealed class LockState {
  const LockState();
}

class LockChecking extends LockState {
  const LockChecking();
}

/// The lock feature is disabled — show the app right away.
class LockNotRequired extends LockState {
  const LockNotRequired();
}

class Locked extends LockState {
  final bool biometricsAvailable;

  /// True right after a failed PIN attempt (drives the error text).
  final bool pinFailed;

  const Locked({required this.biometricsAvailable, this.pinFailed = false});

  @override
  bool operator ==(Object other) =>
      other is Locked &&
      biometricsAvailable == other.biometricsAvailable &&
      pinFailed == other.pinFailed;

  @override
  int get hashCode => Object.hash(biometricsAvailable, pinFailed);
}

class LockUnlocked extends LockState {
  const LockUnlocked();
}
