import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/security/app_lock_service.dart';
import 'package:taller/presentation/settings/bloc/lock_settings_bloc.dart';

import '../../../helpers/fake_security.dart';

void main() {
  late AppLockService lockService;

  setUp(() {
    lockService = AppLockService(InMemorySecureKeyValueStore());
  });

  LockSettingsBloc buildBloc() => LockSettingsBloc(lockService);

  group('LockSettingsBloc', () {
    blocTest<LockSettingsBloc, LockSettingsState>(
      'loads the disabled state by default',
      build: buildBloc,
      act: (bloc) => bloc.add(const LockSettingsRequested()),
      expect: () => [const LockSettingsLoaded(enabled: false)],
    );

    blocTest<LockSettingsBloc, LockSettingsState>(
      'enabling stores the PIN and reports pinSaved',
      build: buildBloc,
      act: (bloc) => bloc.add(const LockEnabled('1234')),
      expect: () => [
        const LockSettingsLoaded(
          enabled: true,
          feedback: LockSettingsFeedback.pinSaved,
        ),
      ],
      verify: (_) async {
        expect(await lockService.isEnabled(), isTrue);
        expect(await lockService.verifyPin('1234'), isTrue);
      },
    );

    blocTest<LockSettingsBloc, LockSettingsState>(
      'disabling turns the lock off',
      setUp: () async => lockService.enableWithPin('1234'),
      build: buildBloc,
      act: (bloc) => bloc.add(const LockDisabled()),
      expect: () => [const LockSettingsLoaded(enabled: false)],
      verify: (_) async {
        expect(await lockService.isEnabled(), isFalse);
      },
    );

    blocTest<LockSettingsBloc, LockSettingsState>(
      'changing the PIN with the correct current PIN succeeds',
      setUp: () async => lockService.enableWithPin('1234'),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const LockPinChanged(currentPin: '1234', newPin: '5678'),
      ),
      expect: () => [
        const LockSettingsLoaded(
          enabled: true,
          feedback: LockSettingsFeedback.pinSaved,
        ),
      ],
      verify: (_) async {
        expect(await lockService.verifyPin('5678'), isTrue);
      },
    );

    blocTest<LockSettingsBloc, LockSettingsState>(
      'changing the PIN with a wrong current PIN reports pinIncorrect',
      setUp: () async => lockService.enableWithPin('1234'),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const LockPinChanged(currentPin: '0000', newPin: '5678'),
      ),
      expect: () => [
        const LockSettingsLoaded(
          enabled: true,
          feedback: LockSettingsFeedback.pinIncorrect,
        ),
      ],
      verify: (_) async {
        expect(await lockService.verifyPin('1234'), isTrue);
        expect(await lockService.verifyPin('5678'), isFalse);
      },
    );
  });
}
