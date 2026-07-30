part of 'onboarding_bloc.dart';

sealed class OnboardingState {
  const OnboardingState();
}

class OnboardingInProgress extends OnboardingState {
  const OnboardingInProgress();
}

class OnboardingSaving extends OnboardingState {
  const OnboardingSaving();
}

class OnboardingFinished extends OnboardingState {
  const OnboardingFinished();
}

class OnboardingError extends OnboardingState {
  final String message;

  const OnboardingError(this.message);

  @override
  bool operator ==(Object other) =>
      other is OnboardingError && message == other.message;

  @override
  int get hashCode => message.hashCode;
}
