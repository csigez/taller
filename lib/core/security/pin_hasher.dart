import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 hashing for the app-lock PIN. The PIN itself is never
/// stored or logged — only `salt:hash` goes into secure storage.
class PinHasher {
  const PinHasher._();

  static final Random _random = Random.secure();

  /// Returns an opaque `salt:hash` string to store.
  static String hash(String pin, {String? salt}) {
    final effectiveSalt = salt ?? _generateSalt();
    final digest = sha256.convert(utf8.encode('$effectiveSalt:$pin'));
    return '$effectiveSalt:$digest';
  }

  /// Verifies [pin] against a stored `salt:hash` value.
  static bool verify(String pin, String stored) {
    final separator = stored.indexOf(':');
    if (separator <= 0) return false;
    final salt = stored.substring(0, separator);
    return hash(pin, salt: salt) == stored;
  }

  static String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }
}
