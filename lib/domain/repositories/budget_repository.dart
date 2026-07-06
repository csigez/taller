import '../entities/budget_month.dart';
import '../entities/year_month.dart';

abstract class BudgetRepository {
  /// Upsert — keyed by (month, categoryId).
  Future<void> save(BudgetMonth budgetMonth);
  Future<BudgetMonth?> findByCategoryAndMonth(
    String categoryId,
    YearMonth month,
  );
  Future<List<BudgetMonth>> findByMonth(YearMonth month);

  /// Returns the sum of all assigned amounts in months ≤ [month].
  Future<int> sumAssignedUpToMonth(YearMonth month);
  Future<void> delete(String categoryId, YearMonth month);
}
