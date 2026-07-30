import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/security/app_lock_service.dart';
import 'package:taller/presentation/lock/bloc/lock_bloc.dart';

import '../../../helpers/fake_security.dart';

void main() {
  late InMemorySecureKeyValueStore store;
  late AppLockService lockService;
  late FakeBiometricAuthenticator biometrics;

  setUp(() {
    store = InMemorySecureKeyValueStore();
    lockService = AppLockService(store);
    biometrics = FakeBiometricAuthenticator();
  });

  LockBloc buildBloc() =>
      LockBloc(lockService: lockService, biometrics: biometrics);

  group('LockBloc', () {
    blocTest<LockBloc, LockState>(
      'emits LockNotRequired when the lock is disabled',
      build: buildBloc,
      act: (bloc) => bloc.add(const LockStatusRequested()),
      expect: () => [const LockNotRequired()],
    );

    blocTest<LockBloc, LockState>(
      'emits Locked when the lock is enabled',
      setUp: () async {
        await lockService.enableWithPin('1234');
        biometrics.available = true;
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const LockStatusRequested()),
      expect: () => [const Locked(biometricsAvailable: true)],
    );

    blocTest<LockBloc, LockState>(
      'unlocks on a correct PIN',
      setUp: () async => lockService.enableWithPin('1234'),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LockStatusRequested())
        ..add(const PinUnlockSubmitted('1234')),
      expect: () => [
        const Locked(biometricsAvailable: false),
        const LockUnlocked(),
      ],
    );

    blocTest<LockBloc, LockState>(
      'stays locked with pinFailed on a wrong PIN',
      setUp: () async => lockService.enableWithPin('1234'),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LockStatusRequested())
        ..add(const PinUnlockSubmitted('9999')),
      expect: () => [
        const Locked(biometricsAvailable: false),
        const Locked(biometricsAvailable: false, pinFailed: true),
      ],
    );

    blocTest<LockBloc, LockState>(
      'unlocks on successful biometric authentication',
      setUp: () async {
        await lockService.enableWithPin('1234');
        biometrics
          ..available = true
          ..authenticateResult = true;
      },
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LockStatusRequested())
        ..add(const BiometricUnlockRequested('unlock')),
      expect: () => [
        const Locked(biometricsAvailable: true),
        const LockUnlocked(),
      ],
    );

    blocTest<LockBloc, LockState>(
      'stays locked when biometric authentication fails',
      setUp: () async {
        await lockService.enableWithPin('1234');
        biometrics.available = true;
      },
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LockStatusRequested())
        ..add(const BiometricUnlockRequested('unlock')),
      expect: () => [const Locked(biometricsAvailable: true)],
    );

    blocTest<LockBloc, LockState>(
      're-locks an unlocked app when it returns to the foreground',
      setUp: () async => lockService.enableWithPin('1234'),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LockStatusRequested())
        ..add(const PinUnlockSubmitted('1234'))
        ..add(const AppReturnedToForeground()),
      expect: () => [
        const Locked(biometricsAvailable: false),
        const LockUnlocked(),
        const Locked(biometricsAvailable: false),
      ],
    );

    blocTest<LockBloc, LockState>(
      'foreground event does not lock when the lock is disabled',
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LockStatusRequested())
        ..add(const AppReturnedToForeground()),
      expect: () => [const LockNotRequired()],
    );
  });
}
