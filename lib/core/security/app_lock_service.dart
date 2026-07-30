import 'pin_hasher.dart';
import 'secure_key_value_store.dart';

/// Manages the app-lock configuration: whether the lock is enabled and the
/// (hashed) PIN it can be unlocked with.
class AppLockService {
  static const _enabledKey = 'app_lock_enabled';
  static const _pinHashKey = 'app_lock_pin_hash';

  final SecureKeyValueStore _store;

  const AppLockService(this._store);

  Future<bool> isEnabled() async => await _store.read(_enabledKey) == 'true';

  Future<bool> hasPin() async => await _store.read(_pinHashKey) != null;

  /// Stores the hashed [pin] and enables the lock in one step.
  Future<void> enableWithPin(String pin) async {
    await _store.write(_pinHashKey, PinHasher.hash(pin));
    await _store.write(_enabledKey, 'true');
  }

  /// Disables the lock; the stored PIN hash is removed as well.
  Future<void> disable() async {
    await _store.write(_enabledKey, 'false');
    await _store.delete(_pinHashKey);
  }

  /// Replaces the PIN. The caller must have verified the current PIN first.
  Future<void> changePin(String newPin) async {
    await _store.write(_pinHashKey, PinHasher.hash(newPin));
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _store.read(_pinHashKey);
    if (stored == null) return false;
    return PinHasher.verify(pin, stored);
  }
}
