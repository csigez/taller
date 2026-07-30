import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/security/app_lock_service.dart';

import '../../helpers/fake_security.dart';

void main() {
  late InMemorySecureKeyValueStore store;
  late AppLockService service;

  setUp(() {
    store = InMemorySecureKeyValueStore();
    service = AppLockService(store);
  });

  group('AppLockService', () {
    test('is disabled and has no PIN by default', () async {
      expect(await service.isEnabled(), isFalse);
      expect(await service.hasPin(), isFalse);
    });

    test('enableWithPin enables the lock and stores a verifiable PIN', () async {
      await service.enableWithPin('1234');

      expect(await service.isEnabled(), isTrue);
      expect(await service.hasPin(), isTrue);
      expect(await service.verifyPin('1234'), isTrue);
      expect(await service.verifyPin('9999'), isFalse);
    });

    test('the PIN is not stored in plaintext', () async {
      await service.enableWithPin('1234');

      for (final value in store.values.values) {
        expect(value.contains('1234'), isFalse);
      }
    });

    test('disable turns the lock off and removes the PIN', () async {
      await service.enableWithPin('1234');
      await service.disable();

      expect(await service.isEnabled(), isFalse);
      expect(await service.hasPin(), isFalse);
      expect(await service.verifyPin('1234'), isFalse);
    });

    test('changePin replaces the accepted PIN', () async {
      await service.enableWithPin('1234');
      await service.changePin('5678');

      expect(await service.verifyPin('1234'), isFalse);
      expect(await service.verifyPin('5678'), isTrue);
    });
  });
}
