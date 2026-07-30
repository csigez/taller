import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../core/security/app_lock_service.dart';
import '../../../core/security/biometric_authenticator.dart';

part 'lock_event.dart';
part 'lock_state.dart';

class LockBloc extends Bloc<LockEvent, LockState> {
  final AppLockService _lockService;
  final BiometricAuthenticator _biometrics;

  LockBloc({
    required this._lockService,
    required this._biometrics,
  }) : super(const LockChecking()) {
    on<LockEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(LockEvent event, Emitter<LockState> emit) async {
    switch (event) {
      case LockStatusRequested():
        await _lock(emit);
      case AppReturnedToForeground():
        // Only re-lock; never unlock as a side effect of a lifecycle event.
        if (state is LockUnlocked || state is LockNotRequired) {
          await _lock(emit);
        }
      case BiometricUnlockRequested(:final localizedReason):
        if (state case Locked(:final biometricsAvailable)) {
          if (!biometricsAvailable) return;
          final success = await _biometrics.authenticate(localizedReason);
          if (success) {
            emit(const LockUnlocked());
          }
        }
      case PinUnlockSubmitted(:final pin):
        if (state case Locked(:final biometricsAvailable)) {
          if (await _lockService.verifyPin(pin)) {
            emit(const LockUnlocked());
          } else {
            emit(Locked(
              biometricsAvailable: biometricsAvailable,
              pinFailed: true,
            ));
          }
        }
    }
  }

  Future<void> _lock(Emitter<LockState> emit) async {
    try {
      if (!await _lockService.isEnabled()) {
        emit(const LockNotRequired());
        return;
      }
      emit(Locked(biometricsAvailable: await _biometrics.isAvailable));
    } catch (_) {
      // Secure storage failed — fail open rather than brick the app: the
      // lock protects against casual snooping, not a compromised device.
      emit(const LockNotRequired());
    }
  }
}
