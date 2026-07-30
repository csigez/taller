import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/usecases/create_account.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeAccountRepository accountRepo;
  late FakeTransactionRepository transactionRepo;
  late CreateAccount createAccount;

  setUp(() {
    accountRepo = FakeAccountRepository();
    transactionRepo = FakeTransactionRepository();
    createAccount = CreateAccount(
      accountRepository: accountRepo,
      transactionRepository: transactionRepo,
    );
  });

  group('CreateAccount', () {
    test('saves an account with the given name and type', () async {
      final account = await createAccount(
        name: 'Folyószámla',
        type: AccountType.checking,
      );

      expect(account.name, 'Folyószámla');
      expect(account.type, AccountType.checking);
      expect(await accountRepo.findById(account.id), account);
    });

    test('does not record any transaction when opening balance is zero', () async {
      await createAccount(name: 'Készpénz', type: AccountType.cash);

      expect(await transactionRepo.findAll(), isEmpty);
    });

    test('records an opening-balance transaction when non-zero', () async {
      final account = await createAccount(
        name: 'Folyószámla',
        type: AccountType.checking,
        openingBalance: 120000,
      );

      final transactions = await transactionRepo.findAll();
      expect(transactions, hasLength(1));
      expect(transactions.single.accountId, account.id);
      expect(transactions.single.amount, 120000);
      expect(transactions.single.isCleared, isTrue);
    });

    test('supports a negative opening balance (e.g. credit card debt)', () async {
      final account = await createAccount(
        name: 'Hitelkártya',
        type: AccountType.creditCard,
        openingBalance: -30000,
      );

      final transactions = await transactionRepo.findAll();
      expect(transactions.single.amount, -30000);
      expect(transactions.single.accountId, account.id);
    });

    test('generates a distinct id for each created account', () async {
      final first = await createAccount(name: 'A', type: AccountType.cash);
      final second = await createAccount(name: 'B', type: AccountType.cash);

      expect(first.id, isNot(second.id));
    });
  });
}
