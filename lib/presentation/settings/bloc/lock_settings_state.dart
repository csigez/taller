part of 'lock_settings_bloc.dart';

/// One-shot feedback for the last settings action, consumed by a
/// BlocListener (snackbar).
enum LockSettingsFeedback { none, pinSaved, pinIncorrect }

sealed class LockSettingsState {
  const LockSettingsState();
}

class LockSettingsLoading extends LockSettingsState {
  const LockSettingsLoading();
}

class LockSettingsError extends LockSettingsState {
  final String message;

  const LockSettingsError(this.message);

  @override
  bool operator ==(Object other) =>
      other is LockSettingsError && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

class LockSettingsLoaded extends LockSettingsState {
  final bool enabled;
  final LockSettingsFeedback feedback;

  const LockSettingsLoaded({
    required this.enabled,
    this.feedback = LockSettingsFeedback.none,
  });

  @override
  bool operator ==(Object other) =>
      other is LockSettingsLoaded &&
      enabled == other.enabled &&
      feedback == other.feedback;

  @override
  int get hashCode => Object.hash(enabled, feedback);
}
