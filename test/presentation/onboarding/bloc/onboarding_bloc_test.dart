import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/onboarding/onboarding_service.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/usecases/create_account.dart';
import 'package:taller/presentation/onboarding/bloc/onboarding_bloc.dart';

import '../../../helpers/fake_repositories.dart';
import '../../../helpers/fake_security.dart';

void main() {
  late FakeAccountRepository accountRepository;
  late FakeCategoryRepository categoryRepository;
  late FakeTransactionRepository transactionRepository;
  late InMemorySecureKeyValueStore store;
  late OnboardingService onboardingService;

  setUp(() {
    accountRepository = FakeAccountRepository();
    categoryRepository = FakeCategoryRepository();
    transactionRepository = FakeTransactionRepository();
    store = InMemorySecureKeyValueStore();
    onboardingService = OnboardingService(store);
  });

  OnboardingBloc buildBloc() => OnboardingBloc(
    createAccount: CreateAccount(
      accountRepository: accountRepository,
      transactionRepository: transactionRepository,
    ),
    categoryRepository: categoryRepository,
    onboardingService: onboardingService,
  );

  const submitted = OnboardingSubmitted(
    accountName: 'Folyószámla',
    accountType: AccountType.checking,
    openingBalance: 250000,
    categories: [
      Category(id: 'cat-1', name: 'Lakhatás'),
      Category(id: 'cat-2', name: 'Élelmiszer'),
    ],
  );

  group('OnboardingBloc', () {
    blocTest<OnboardingBloc, OnboardingState>(
      'creates the account with opening balance, saves the categories and '
      'marks onboarding as done',
      build: buildBloc,
      act: (bloc) => bloc.add(submitted),
      expect: () => [const OnboardingSaving(), const OnboardingFinished()],
      verify: (_) async {
        final accounts = await accountRepository.findAll();
        expect(accounts.single.name, 'Folyószámla');

        final transactions = await transactionRepository.findAll();
        expect(transactions.single.amount, 250000);
        expect(transactions.single.accountId, accounts.single.id);

        final categories = await categoryRepository.findAll();
        expect(categories.map((c) => c.name), ['Lakhatás', 'Élelmiszer']);

        expect(await onboardingService.isCompleted(), isTrue);
      },
    );

    blocTest<OnboardingBloc, OnboardingState>(
      'emits an error and does not complete onboarding when saving fails',
      setUp: () => accountRepository.errorToThrow = Exception('db down'),
      build: buildBloc,
      act: (bloc) => bloc.add(submitted),
      expect: () => [
        const OnboardingSaving(),
        const OnboardingError('Exception: db down'),
      ],
      verify: (_) async {
        expect(await onboardingService.isCompleted(), isFalse);
      },
    );
  });
}
