import '../entities/budget_month.dart';
import '../entities/year_month.dart';
import '../repositories/budget_repository.dart';

class AssignMoneyToCategory {
  final BudgetRepository _budgetRepository;

  const AssignMoneyToCategory(this._budgetRepository);

  Future<void> call({
    required String categoryId,
    required YearMonth month,
    required int amount,
  }) async {
    await _budgetRepository.save(
      BudgetMonth(
        month: month,
        categoryId: categoryId,
        assignedAmount: amount,
      ),
    );
  }
}
