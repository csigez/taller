import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/account_summary.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/usecases/create_account.dart';
import 'package:taller/domain/usecases/get_accounts_overview.dart';
import 'package:taller/presentation/accounts/bloc/account_bloc.dart';

import '../../../helpers/fake_repositories.dart';

void main() {
  late FakeAccountRepository accountRepo;
  late FakeTransactionRepository transactionRepo;
  late GetAccountsOverview getAccountsOverview;
  late CreateAccount createAccount;

  const checking = Account(
    id: 'acc-checking',
    name: 'Folyószámla',
    type: AccountType.checking,
  );
  const cash = Account(id: 'acc-cash', name: 'Készpénz', type: AccountType.cash);

  AccountBloc buildBloc() => AccountBloc(
    accountRepository: accountRepo,
    getAccountsOverview: getAccountsOverview,
    createAccount: createAccount,
  );

  setUp(() {
    accountRepo = FakeAccountRepository();
    transactionRepo = FakeTransactionRepository();
    getAccountsOverview = GetAccountsOverview(
      accountRepository: accountRepo,
      transactionRepository: transactionRepo,
    );
    createAccount = CreateAccount(
      accountRepository: accountRepo,
      transactionRepository: transactionRepo,
    );
  });

  group('AccountBloc', () {
    blocTest<AccountBloc, AccountState>(
      'emits [loading, loaded] with an empty list when there are no accounts',
      build: buildBloc,
      act: (bloc) => bloc.add(const AccountsRequested()),
      expect: () => [const AccountLoading(), const AccountLoaded([])],
    );

    blocTest<AccountBloc, AccountState>(
      'emits [loading, loaded] with existing accounts and their balances',
      build: buildBloc,
      setUp: () async {
        await accountRepo.save(checking);
        await accountRepo.save(cash);
        await transactionRepo.save(
          Transaction(
            id: 'tx1',
            accountId: 'acc-checking',
            amount: 100000,
            date: DateTime(2026, 1, 1),
            payee: 'Munkáltató',
          ),
        );
      },
      act: (bloc) => bloc.add(const AccountsRequested()),
      expect: () => [
        const AccountLoading(),
        const AccountLoaded([
          AccountSummary(account: checking, balance: 100000),
          AccountSummary(account: cash, balance: 0),
        ]),
      ],
    );

    blocTest<AccountBloc, AccountState>(
      'AccountCreated creates the account with an opening balance and reloads',
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AccountCreated(
          name: 'Folyószámla',
          type: AccountType.checking,
          openingBalance: 50000,
        ),
      ),
      expect: () => [
        const AccountLoading(),
        isA<AccountLoaded>()
            .having((s) => s.accounts, 'accounts', hasLength(1))
            .having((s) => s.accounts.single.balance, 'balance', 50000)
            .having((s) => s.accounts.single.account.name, 'name', 'Folyószámla'),
      ],
      verify: (_) async {
        final accounts = await accountRepo.findAll();
        expect(accounts, hasLength(1));
        final transactions = await transactionRepo.findAll();
        expect(transactions.single.amount, 50000);
      },
    );

    blocTest<AccountBloc, AccountState>(
      'AccountUpdated saves the edited account and reloads the list',
      build: buildBloc,
      setUp: () async => accountRepo.save(checking),
      act: (bloc) => bloc.add(
        const AccountUpdated(
          Account(id: 'acc-checking', name: 'Közös számla', type: AccountType.checking),
        ),
      ),
      expect: () => [
        const AccountLoading(),
        const AccountLoaded([
          AccountSummary(
            account: Account(
              id: 'acc-checking',
              name: 'Közös számla',
              type: AccountType.checking,
            ),
            balance: 0,
          ),
        ]),
      ],
    );

    blocTest<AccountBloc, AccountState>(
      'AccountDeleted removes the account and reloads the list',
      build: buildBloc,
      setUp: () async {
        await accountRepo.save(checking);
        await accountRepo.save(cash);
      },
      act: (bloc) => bloc.add(const AccountDeleted('acc-checking')),
      expect: () => [
        const AccountLoading(),
        const AccountLoaded([AccountSummary(account: cash, balance: 0)]),
      ],
    );

    blocTest<AccountBloc, AccountState>(
      'emits an error state when the repository fails to load',
      build: () {
        accountRepo.errorToThrow = Exception('db unavailable');
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AccountsRequested()),
      expect: () => [
        const AccountLoading(),
        const AccountError('Exception: db unavailable'),
      ],
    );

    blocTest<AccountBloc, AccountState>(
      'emits an error state when creating a new account fails',
      build: () {
        accountRepo.errorToThrow = Exception('disk full');
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AccountCreated(name: 'Folyószámla', type: AccountType.checking),
      ),
      expect: () => [const AccountError('Exception: disk full')],
    );
  });
}
