import '../../domain/entities/budget_month.dart';
import '../../domain/entities/year_month.dart';
import '../../domain/repositories/budget_repository.dart';
import '../local/app_database.dart';
import '../local/daos/budget_months_dao.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetMonthsDao _dao;

  const BudgetRepositoryImpl(this._dao);

  @override
  Future<void> save(BudgetMonth budgetMonth) =>
      _dao.upsertBudgetMonth(_toCompanion(budgetMonth));

  @override
  Future<BudgetMonth?> findByCategoryAndMonth(
    String categoryId,
    YearMonth month,
  ) async {
    final row = await _dao.findByCategoryAndMonth(
      categoryId,
      month.year,
      month.month,
    );
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<BudgetMonth>> findByMonth(YearMonth month) async =>
      (await _dao.findByMonth(month.year, month.month)).map(_toEntity).toList();

  @override
  Future<int> sumAssignedUpToMonth(YearMonth month) =>
      _dao.sumAssignedUpToMonth(month.year, month.month);

  @override
  Future<void> delete(String categoryId, YearMonth month) =>
      _dao.deleteByCategoryAndMonth(categoryId, month.year, month.month);

  BudgetMonthsTableCompanion _toCompanion(BudgetMonth budgetMonth) =>
      BudgetMonthsTableCompanion.insert(
        year: budgetMonth.month.year,
        month: budgetMonth.month.month,
        categoryId: budgetMonth.categoryId,
        assignedAmount: budgetMonth.assignedAmount,
      );

  BudgetMonth _toEntity(BudgetMonthRow row) => BudgetMonth(
    month: YearMonth(row.year, row.month),
    categoryId: row.categoryId,
    assignedAmount: row.assignedAmount,
  );
}
