import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/usecases/assign_money_to_category.dart';
import 'package:taller/domain/usecases/calculate_ready_to_assign.dart';
import 'package:taller/domain/usecases/record_transaction.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeTransactionRepository txRepo;
  late FakeBudgetRepository budgetRepo;
  late CalculateReadyToAssign calculateRTA;
  late AssignMoneyToCategory assignMoney;
  late RecordTransaction recordTx;

  const jan = YearMonth(2026, 1);
  const feb = YearMonth(2026, 2);
  const dec2025 = YearMonth(2025, 12);

  setUp(() {
    txRepo = FakeTransactionRepository();
    budgetRepo = FakeBudgetRepository();
    calculateRTA = CalculateReadyToAssign(
      transactionRepository: txRepo,
      budgetRepository: budgetRepo,
    );
    assignMoney = AssignMoneyToCategory(budgetRepo);
    recordTx = RecordTransaction(txRepo);
  });

  group('CalculateReadyToAssign', () {
    test('returns zero when there is no income and no assignments', () async {
      final result = await calculateRTA(jan);
      expect(result, 0);
    });

    test('returns total income when nothing has been assigned', () async {
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 1, 1),
        payee: 'Munkáltató',
      ));

      final result = await calculateRTA(jan);
      expect(result, 300000);
    });

    test('subtracts assigned amounts from income', () async {
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 1, 1),
        payee: 'Munkáltató',
      ));
      await assignMoney(categoryId: 'cat1', month: jan, amount: 80000);
      await assignMoney(categoryId: 'cat2', month: jan, amount: 50000);

      final result = await calculateRTA(jan);
      expect(result, 170000); // 300000 - 80000 - 50000
    });

    test('returns zero when all income is assigned', () async {
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: 100000,
        date: DateTime(2026, 1, 5),
        payee: 'Munkáltató',
      ));
      await assignMoney(categoryId: 'cat1', month: jan, amount: 100000);

      final result = await calculateRTA(jan);
      expect(result, 0);
    });

    test('returns negative when assigned exceeds income (over-assignment)', () async {
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: 50000,
        date: DateTime(2026, 1, 5),
        payee: 'Kis bevétel',
      ));
      await assignMoney(categoryId: 'cat1', month: jan, amount: 80000);

      final result = await calculateRTA(jan);
      expect(result, -30000);
    });

    test('income from previous months is counted (YNAB roll-over)', () async {
      // December income not yet assigned rolls into January
      await recordTx(Transaction(
        id: 'tx-dec',
        accountId: 'acc1',
        amount: 200000,
        date: DateTime(2025, 12, 31),
        payee: 'Munkáltató',
      ));
      await recordTx(Transaction(
        id: 'tx-jan',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 1, 31),
        payee: 'Munkáltató',
      ));
      // Only 100k assigned in December
      await assignMoney(categoryId: 'cat1', month: dec2025, amount: 100000);

      // When querying January: both months' income, both months' assigned
      final result = await calculateRTA(jan);
      expect(result, 400000); // (200k + 300k) - 100k
    });

    test('income from future months is NOT counted', () async {
      await recordTx(Transaction(
        id: 'tx-feb',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 2, 1), // February income
        payee: 'Munkáltató',
      ));

      // Query January — February income must not be included
      final result = await calculateRTA(jan);
      expect(result, 0);
    });

    test('assignments from future months are NOT subtracted', () async {
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 1, 1),
        payee: 'Munkáltató',
      ));
      // Assign in February (future)
      await assignMoney(categoryId: 'cat1', month: feb, amount: 100000);

      // Query January — February assignment should not be included
      final result = await calculateRTA(jan);
      expect(result, 300000);
    });

    test('expense transactions (negative amounts) do NOT reduce ready to assign', () async {
      await recordTx(Transaction(
        id: 'tx-income',
        accountId: 'acc1',
        amount: 300000,
        date: DateTime(2026, 1, 1),
        payee: 'Munkáltató',
      ));
      // Expense: does NOT reduce ready-to-assign (it reduces category available)
      await recordTx(Transaction(
        id: 'tx-expense',
        accountId: 'acc1',
        categoryId: 'cat1',
        amount: -50000,
        date: DateTime(2026, 1, 10),
        payee: 'Tesco',
      ));
      await assignMoney(categoryId: 'cat1', month: jan, amount: 150000);

      // RTA = income - assigned = 300k - 150k = 150k
      // The 50k expense comes out of the category's available, not RTA
      final result = await calculateRTA(jan);
      expect(result, 150000);
    });

    test('income is accumulated across multiple months', () async {
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        amount: 100000,
        date: DateTime(2025, 12, 1),
        payee: 'Munkáltató',
      ));
      await recordTx(Transaction(
        id: 'tx2',
        accountId: 'acc1',
        amount: 200000,
        date: DateTime(2026, 1, 1),
        payee: 'Munkáltató',
      ));
      await assignMoney(categoryId: 'cat1', month: dec2025, amount: 50000);
      await assignMoney(categoryId: 'cat1', month: jan, amount: 80000);

      final result = await calculateRTA(jan);
      expect(result, 170000); // (100k + 200k) - (50k + 80k)
    });
  });
}
