import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/budget_months_table.dart';

part 'budget_months_dao.g.dart';

@DriftAccessor(tables: [BudgetMonthsTable])
class BudgetMonthsDao extends DatabaseAccessor<AppDatabase>
    with _$BudgetMonthsDaoMixin {
  BudgetMonthsDao(super.db);

  Future<void> upsertBudgetMonth(Insertable<BudgetMonthRow> entry) =>
      into(budgetMonthsTable).insertOnConflictUpdate(entry);

  Future<BudgetMonthRow?> findByCategoryAndMonth(
    String categoryId,
    int year,
    int month,
  ) =>
      (select(budgetMonthsTable)..where(
            (t) =>
                t.categoryId.equals(categoryId) &
                t.year.equals(year) &
                t.month.equals(month),
          ))
          .getSingleOrNull();

  Future<List<BudgetMonthRow>> findByMonth(int year, int month) => (select(
    budgetMonthsTable,
  )..where((t) => t.year.equals(year) & t.month.equals(month))).get();

  /// Az összes olyan hónapban leosztott (assigned) összeget adja vissza,
  /// amely [year]/[month]-nál korábbi vagy azzal megegyező — mivel a hónap
  /// nem egyetlen dátum oszlop, ezért (year, month) párként kell
  /// összehasonlítani.
  Future<int> sumAssignedUpToMonth(int year, int month) async {
    final sumExpr = budgetMonthsTable.assignedAmount.sum();
    final query = selectOnly(budgetMonthsTable)
      ..addColumns([sumExpr])
      ..where(
        budgetMonthsTable.year.isSmallerThanValue(year) |
            (budgetMonthsTable.year.equals(year) &
                budgetMonthsTable.month.isSmallerOrEqualValue(month)),
      );
    final row = await query.getSingle();
    return row.read(sumExpr) ?? 0;
  }

  Future<void> deleteByCategoryAndMonth(
    String categoryId,
    int year,
    int month,
  ) =>
      (delete(budgetMonthsTable)..where(
            (t) =>
                t.categoryId.equals(categoryId) &
                t.year.equals(year) &
                t.month.equals(month),
          ))
          .go();
}
