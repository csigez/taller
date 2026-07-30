part of 'onboarding_bloc.dart';

sealed class OnboardingEvent {
  const OnboardingEvent();
}

/// The wizard's final step: create the first account, save the selected
/// starter categories, and mark onboarding as done.
class OnboardingSubmitted extends OnboardingEvent {
  final String accountName;
  final AccountType accountType;
  final int openingBalance;
  final List<Category> categories;

  const OnboardingSubmitted({
    required this.accountName,
    required this.accountType,
    required this.openingBalance,
    required this.categories,
  });
}
