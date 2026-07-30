import '../security/secure_key_value_store.dart';

/// Remembers whether the first-run onboarding has been completed.
/// Reuses the secure key-value store abstraction instead of pulling in a
/// separate preferences package for a single flag.
class OnboardingService {
  static const _completedKey = 'onboarding_completed';

  final SecureKeyValueStore _store;

  const OnboardingService(this._store);

  Future<bool> isCompleted() async =>
      await _store.read(_completedKey) == 'true';

  Future<void> markCompleted() => _store.write(_completedKey, 'true');
}
