import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../core/security/app_lock_service.dart';

part 'lock_settings_event.dart';
part 'lock_settings_state.dart';

class LockSettingsBloc extends Bloc<LockSettingsEvent, LockSettingsState> {
  final AppLockService _lockService;

  LockSettingsBloc(this._lockService) : super(const LockSettingsLoading()) {
    on<LockSettingsEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    LockSettingsEvent event,
    Emitter<LockSettingsState> emit,
  ) async {
    try {
      await _handle(event, emit);
    } catch (e) {
      emit(LockSettingsError(e.toString()));
    }
  }

  Future<void> _handle(
    LockSettingsEvent event,
    Emitter<LockSettingsState> emit,
  ) async {
    switch (event) {
      case LockSettingsRequested():
        emit(LockSettingsLoaded(enabled: await _lockService.isEnabled()));
      case LockEnabled(:final pin):
        await _lockService.enableWithPin(pin);
        emit(const LockSettingsLoaded(
          enabled: true,
          feedback: LockSettingsFeedback.pinSaved,
        ));
      case LockDisabled():
        await _lockService.disable();
        emit(const LockSettingsLoaded(enabled: false));
      case LockPinChanged(:final currentPin, :final newPin):
        if (await _lockService.verifyPin(currentPin)) {
          await _lockService.changePin(newPin);
          emit(const LockSettingsLoaded(
            enabled: true,
            feedback: LockSettingsFeedback.pinSaved,
          ));
        } else {
          emit(const LockSettingsLoaded(
            enabled: true,
            feedback: LockSettingsFeedback.pinIncorrect,
          ));
        }
    }
  }
}
