import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/usecases/assign_money_to_category.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeBudgetRepository budgetRepo;
  late AssignMoneyToCategory useCase;

  setUp(() {
    budgetRepo = FakeBudgetRepository();
    useCase = AssignMoneyToCategory(budgetRepo);
  });

  group('AssignMoneyToCategory', () {
    test('creates a BudgetMonth entry with the given amount', () async {
      const month = YearMonth(2026, 1);
      await useCase(categoryId: 'cat1', month: month, amount: 50000);

      final result = await budgetRepo.findByCategoryAndMonth('cat1', month);
      expect(result, isNotNull);
      expect(result!.assignedAmount, 50000);
      expect(result.categoryId, 'cat1');
      expect(result.month, month);
    });

    test('overwrites the previous assignment (upsert semantics)', () async {
      const month = YearMonth(2026, 1);
      await useCase(categoryId: 'cat1', month: month, amount: 50000);
      await useCase(categoryId: 'cat1', month: month, amount: 30000);

      final result = await budgetRepo.findByCategoryAndMonth('cat1', month);
      expect(result!.assignedAmount, 30000);
    });

    test('different months are stored independently', () async {
      const jan = YearMonth(2026, 1);
      const feb = YearMonth(2026, 2);
      await useCase(categoryId: 'cat1', month: jan, amount: 10000);
      await useCase(categoryId: 'cat1', month: feb, amount: 20000);

      final janResult = await budgetRepo.findByCategoryAndMonth('cat1', jan);
      final febResult = await budgetRepo.findByCategoryAndMonth('cat1', feb);
      expect(janResult!.assignedAmount, 10000);
      expect(febResult!.assignedAmount, 20000);
    });

    test('different categories in the same month are stored independently', () async {
      const month = YearMonth(2026, 1);
      await useCase(categoryId: 'cat1', month: month, amount: 10000);
      await useCase(categoryId: 'cat2', month: month, amount: 20000);

      final cat1 = await budgetRepo.findByCategoryAndMonth('cat1', month);
      final cat2 = await budgetRepo.findByCategoryAndMonth('cat2', month);
      expect(cat1!.assignedAmount, 10000);
      expect(cat2!.assignedAmount, 20000);
    });

    test('can assign zero to clear a category', () async {
      const month = YearMonth(2026, 1);
      await useCase(categoryId: 'cat1', month: month, amount: 50000);
      await useCase(categoryId: 'cat1', month: month, amount: 0);

      final result = await budgetRepo.findByCategoryAndMonth('cat1', month);
      expect(result!.assignedAmount, 0);
    });
  });
}
