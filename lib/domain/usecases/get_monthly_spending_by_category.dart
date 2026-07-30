import '../entities/category_spending.dart';
import '../entities/year_month.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';

/// Sums the month's expenses (negative amounts) per category, largest first.
/// Income is excluded — this feeds the spending reports.
class GetMonthlySpendingByCategory {
  final CategoryRepository categoryRepository;
  final TransactionRepository transactionRepository;

  const GetMonthlySpendingByCategory({
    required this.categoryRepository,
    required this.transactionRepository,
  });

  Future<List<CategorySpending>> call(YearMonth month) async {
    final transactions = await transactionRepository.findByMonth(month);
    final categories = await categoryRepository.findAll();
    final categoriesById = {for (final c in categories) c.id: c};

    final spentByCategoryId = <String?, int>{};
    for (final transaction in transactions) {
      if (transaction.amount >= 0) continue;
      spentByCategoryId.update(
        transaction.categoryId,
        (sum) => sum + transaction.amount.abs(),
        ifAbsent: () => transaction.amount.abs(),
      );
    }

    final result = <CategorySpending>[
      for (final entry in spentByCategoryId.entries)
        CategorySpending(
          category: entry.key == null ? null : categoriesById[entry.key],
          spent: entry.value,
        ),
    ]..sort((a, b) => b.spent.compareTo(a.spent));
    return result;
  }
}
