import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/usecases/get_monthly_spending_by_category.dart';

import '../../helpers/fake_repositories.dart';

void main() {
  late FakeCategoryRepository categoryRepository;
  late FakeTransactionRepository transactionRepository;
  late GetMonthlySpendingByCategory useCase;

  const month = YearMonth(2026, 7);
  const food = Category(id: 'cat-food', name: 'Élelmiszer');
  const transport = Category(id: 'cat-transport', name: 'Közlekedés');

  setUp(() {
    categoryRepository = FakeCategoryRepository();
    transactionRepository = FakeTransactionRepository();
    useCase = GetMonthlySpendingByCategory(
      categoryRepository: categoryRepository,
      transactionRepository: transactionRepository,
    );
  });

  Transaction tx(
    String id, {
    String? categoryId,
    required int amount,
    int day = 10,
    int monthOfYear = 7,
  }) => Transaction(
    id: id,
    accountId: 'acc-1',
    categoryId: categoryId,
    amount: amount,
    date: DateTime(2026, monthOfYear, day),
    payee: 'p',
  );

  test('returns empty list when there are no transactions', () async {
    expect(await useCase(month), isEmpty);
  });

  test('sums expenses per category as positive amounts, largest first', () async {
    await categoryRepository.save(food);
    await categoryRepository.save(transport);
    await transactionRepository.save(tx('t1', categoryId: food.id, amount: -3000));
    await transactionRepository.save(tx('t2', categoryId: food.id, amount: -2000));
    await transactionRepository.save(
      tx('t3', categoryId: transport.id, amount: -10000),
    );

    final result = await useCase(month);

    expect(result.length, 2);
    expect(result[0].category, transport);
    expect(result[0].spent, 10000);
    expect(result[1].category, food);
    expect(result[1].spent, 5000);
  });

  test('excludes income and other months', () async {
    await categoryRepository.save(food);
    await transactionRepository.save(tx('t1', categoryId: food.id, amount: -3000));
    await transactionRepository.save(
      tx('t2', categoryId: food.id, amount: 250000),
    );
    await transactionRepository.save(
      tx('t3', categoryId: food.id, amount: -9999, monthOfYear: 6),
    );

    final result = await useCase(month);

    expect(result.single.spent, 3000);
  });

  test('collects uncategorized spending under a null category', () async {
    await transactionRepository.save(tx('t1', amount: -1500));

    final result = await useCase(month);

    expect(result.single.category, isNull);
    expect(result.single.spent, 1500);
  });
}
