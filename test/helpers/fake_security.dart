import 'package:taller/core/security/biometric_authenticator.dart';
import 'package:taller/core/security/secure_key_value_store.dart';

class InMemorySecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class FakeBiometricAuthenticator implements BiometricAuthenticator {
  bool available;
  bool authenticateResult;
  int authenticateCallCount = 0;

  FakeBiometricAuthenticator({
    this.available = false,
    this.authenticateResult = false,
  });

  @override
  Future<bool> get isAvailable async => available;

  @override
  Future<bool> authenticate(String localizedReason) async {
    authenticateCallCount++;
    return authenticateResult;
  }
}
