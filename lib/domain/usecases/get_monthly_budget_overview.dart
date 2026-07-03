import '../entities/category_budget_entry.dart';
import '../entities/year_month.dart';
import '../repositories/budget_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';

class GetMonthlyBudgetOverview {
  final CategoryRepository categoryRepository;
  final BudgetRepository budgetRepository;
  final TransactionRepository transactionRepository;

  const GetMonthlyBudgetOverview({
    required this.categoryRepository,
    required this.budgetRepository,
    required this.transactionRepository,
  });

  Future<List<CategoryBudgetEntry>> call(YearMonth month) async {
    final categories = await categoryRepository.findAll();
    final monthTransactions = await transactionRepository.findByMonth(month);

    final activityByCategory = <String, int>{};
    for (final tx in monthTransactions) {
      if (tx.categoryId != null) {
        activityByCategory[tx.categoryId!] =
            (activityByCategory[tx.categoryId!] ?? 0) + tx.amount;
      }
    }

    final entries = <CategoryBudgetEntry>[];
    for (final category in categories) {
      final budget = await budgetRepository.findByCategoryAndMonth(
        category.id,
        month,
      );
      entries.add(
        CategoryBudgetEntry(
          category: category,
          assigned: budget?.assignedAmount ?? 0,
          activity: activityByCategory[category.id] ?? 0,
        ),
      );
    }
    return entries;
  }
}
