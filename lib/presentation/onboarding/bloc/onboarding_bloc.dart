import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../core/onboarding/onboarding_service.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/repositories/category_repository.dart';
import '../../../domain/usecases/create_account.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final CreateAccount _createAccount;
  final CategoryRepository _categoryRepository;
  final OnboardingService _onboardingService;

  OnboardingBloc({
    required this._createAccount,
    required this._categoryRepository,
    required this._onboardingService,
  }) : super(const OnboardingInProgress()) {
    on<OnboardingEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    OnboardingEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    switch (event) {
      case OnboardingSubmitted(
          :final accountName,
          :final accountType,
          :final openingBalance,
          :final categories,
        ):
        emit(const OnboardingSaving());
        try {
          await _createAccount(
            name: accountName,
            type: accountType,
            openingBalance: openingBalance,
          );
          for (final category in categories) {
            await _categoryRepository.save(category);
          }
          await _onboardingService.markCompleted();
          emit(const OnboardingFinished());
        } catch (e) {
          emit(OnboardingError(e.toString()));
        }
    }
  }
}
