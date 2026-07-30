import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/account_summary.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/usecases/get_accounts_overview.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeAccountRepository accountRepo;
  late FakeTransactionRepository transactionRepo;
  late GetAccountsOverview getOverview;

  const checking = Account(
    id: 'acc-checking',
    name: 'Folyószámla',
    type: AccountType.checking,
  );
  const cash = Account(id: 'acc-cash', name: 'Készpénz', type: AccountType.cash);

  setUp(() {
    accountRepo = FakeAccountRepository();
    transactionRepo = FakeTransactionRepository();
    getOverview = GetAccountsOverview(
      accountRepository: accountRepo,
      transactionRepository: transactionRepo,
    );
  });

  group('GetAccountsOverview', () {
    test('returns an empty list when there are no accounts', () async {
      expect(await getOverview(), isEmpty);
    });

    test('returns zero balance for an account with no transactions', () async {
      await accountRepo.save(checking);
      final result = await getOverview();
      expect(result, [const AccountSummary(account: checking, balance: 0)]);
    });

    test('balance sums all transactions for that account', () async {
      await accountRepo.save(checking);
      await transactionRepo.save(
        Transaction(
          id: 'tx1',
          accountId: 'acc-checking',
          amount: 300000,
          date: DateTime(2026, 1, 1),
          payee: 'Munkáltató',
        ),
      );
      await transactionRepo.save(
        Transaction(
          id: 'tx2',
          accountId: 'acc-checking',
          amount: -50000,
          date: DateTime(2026, 1, 5),
          payee: 'Bérbeadó',
        ),
      );

      final result = await getOverview();
      expect(result.single.balance, 250000);
    });

    test('transactions on other accounts do not affect the balance', () async {
      await accountRepo.save(checking);
      await accountRepo.save(cash);
      await transactionRepo.save(
        Transaction(
          id: 'tx1',
          accountId: 'acc-cash',
          amount: -5000,
          date: DateTime(2026, 1, 3),
          payee: 'Lidl',
        ),
      );

      final result = await getOverview();
      final checkingSummary = result.firstWhere((s) => s.account.id == 'acc-checking');
      final cashSummary = result.firstWhere((s) => s.account.id == 'acc-cash');

      expect(checkingSummary.balance, 0);
      expect(cashSummary.balance, -5000);
    });
  });
}
