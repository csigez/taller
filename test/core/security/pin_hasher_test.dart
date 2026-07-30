import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/security/pin_hasher.dart';

void main() {
  group('PinHasher', () {
    test('verify succeeds for the original PIN', () {
      final stored = PinHasher.hash('1234');

      expect(PinHasher.verify('1234', stored), isTrue);
    });

    test('verify fails for a different PIN', () {
      final stored = PinHasher.hash('1234');

      expect(PinHasher.verify('4321', stored), isFalse);
    });

    test('the PIN never appears in the stored value', () {
      final stored = PinHasher.hash('123456');

      expect(stored.contains('123456'), isFalse);
    });

    test('two hashes of the same PIN differ because of the random salt', () {
      expect(PinHasher.hash('1234'), isNot(PinHasher.hash('1234')));
    });

    test('verify fails on a malformed stored value', () {
      expect(PinHasher.verify('1234', 'garbage-without-separator'), isFalse);
    });
  });
}
