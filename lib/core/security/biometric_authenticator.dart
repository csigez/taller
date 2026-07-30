import 'package:local_auth/local_auth.dart';

/// Abstraction over platform biometrics so the lock flow can be tested
/// without the local_auth platform channels.
abstract class BiometricAuthenticator {
  Future<bool> get isAvailable;

  /// Returns true when the user authenticated successfully.
  Future<bool> authenticate(String localizedReason);
}

class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  final LocalAuthentication _auth;

  LocalAuthBiometricAuthenticator([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  @override
  Future<bool> get isAvailable async {
    try {
      return await _auth.canCheckBiometrics && await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String localizedReason) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      // Locked out / not enrolled / cancelled — the PIN fallback still works.
      return false;
    }
  }
}
