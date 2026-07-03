import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/usecases/assign_money_to_category.dart';
import 'package:taller/domain/usecases/get_monthly_budget_overview.dart';
import 'package:taller/domain/usecases/record_transaction.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeCategoryRepository categoryRepo;
  late FakeBudgetRepository budgetRepo;
  late FakeTransactionRepository txRepo;
  late GetMonthlyBudgetOverview getOverview;
  late AssignMoneyToCategory assignMoney;
  late RecordTransaction recordTx;

  const jan = YearMonth(2026, 1);
  const feb = YearMonth(2026, 2);

  final groceries = const Category(id: 'cat-groceries', name: 'Élelmiszer');
  final transport = const Category(id: 'cat-transport', name: 'Közlekedés');

  setUp(() {
    categoryRepo = FakeCategoryRepository();
    budgetRepo = FakeBudgetRepository();
    txRepo = FakeTransactionRepository();
    getOverview = GetMonthlyBudgetOverview(
      categoryRepository: categoryRepo,
      budgetRepository: budgetRepo,
      transactionRepository: txRepo,
    );
    assignMoney = AssignMoneyToCategory(budgetRepo);
    recordTx = RecordTransaction(txRepo);
  });

  group('GetMonthlyBudgetOverview', () {
    test('returns empty list when there are no categories', () async {
      final result = await getOverview(jan);
      expect(result, isEmpty);
    });

    test('returns entry with zero activity when no transactions exist', () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 50000);

      final result = await getOverview(jan);

      expect(result.length, 1);
      expect(result.first.assigned, 50000);
      expect(result.first.activity, 0);
      expect(result.first.available, 50000);
    });

    test('activity reflects spending transactions in the given month', () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 50000);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: groceries.id,
        amount: -12000,
        date: DateTime(2026, 1, 10),
        payee: 'Tesco',
      ));

      final result = await getOverview(jan);
      final entry = result.first;

      expect(entry.assigned, 50000);
      expect(entry.activity, -12000);
      expect(entry.available, 38000);
    });

    test('overspending results in negative available', () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 10000);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: groceries.id,
        amount: -30000,
        date: DateTime(2026, 1, 15),
        payee: 'Lidl',
      ));

      final result = await getOverview(jan);
      final entry = result.first;

      expect(entry.assigned, 10000);
      expect(entry.activity, -30000);
      expect(entry.available, -20000);
    });

    test('category with no assignment shows zero assigned', () async {
      await categoryRepo.save(groceries);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: groceries.id,
        amount: -5000,
        date: DateTime(2026, 1, 5),
        payee: 'SPAR',
      ));

      final result = await getOverview(jan);
      final entry = result.first;

      expect(entry.assigned, 0);
      expect(entry.activity, -5000);
      expect(entry.available, -5000);
    });

    test('uncategorized transactions do not appear in any category activity',
        () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 50000);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: null, // uncategorized
        amount: -8000,
        date: DateTime(2026, 1, 8),
        payee: 'Ismeretlen',
      ));

      final result = await getOverview(jan);
      expect(result.first.activity, 0);
      expect(result.first.available, 50000);
    });

    test('transactions from a different month are excluded', () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 50000);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: groceries.id,
        amount: -5000,
        date: DateTime(2026, 2, 3), // February, not January
        payee: 'Tesco',
      ));

      final result = await getOverview(jan);
      expect(result.first.activity, 0);
    });

    test('multiple categories are each reported independently', () async {
      await categoryRepo.save(groceries);
      await categoryRepo.save(transport);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 50000);
      await assignMoney(categoryId: transport.id, month: jan, amount: 20000);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: groceries.id,
        amount: -15000,
        date: DateTime(2026, 1, 10),
        payee: 'Lidl',
      ));
      await recordTx(Transaction(
        id: 'tx2',
        accountId: 'acc1',
        categoryId: transport.id,
        amount: -4000,
        date: DateTime(2026, 1, 5),
        payee: 'BKK',
      ));

      final result = await getOverview(jan);
      final g = result.firstWhere((e) => e.category.id == groceries.id);
      final t = result.firstWhere((e) => e.category.id == transport.id);

      expect(g.available, 35000); // 50000 - 15000
      expect(t.available, 16000); // 20000 - 4000
    });

    test('income transaction (positive amount) adds to activity', () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: jan, amount: 0);
      await recordTx(Transaction(
        id: 'tx1',
        accountId: 'acc1',
        categoryId: groceries.id,
        amount: 5000, // e.g. refund
        date: DateTime(2026, 1, 20),
        payee: 'Visszatérítés',
      ));

      final result = await getOverview(jan);
      expect(result.first.activity, 5000);
      expect(result.first.available, 5000);
    });

    test('returns correct entry for unassigned category in queried month even if assigned in other month',
        () async {
      await categoryRepo.save(groceries);
      await assignMoney(categoryId: groceries.id, month: feb, amount: 40000);

      // Query january — groceries has no assignment in Jan
      final result = await getOverview(jan);
      expect(result.first.assigned, 0);
      expect(result.first.available, 0);
    });
  });
}
