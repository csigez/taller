// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_months_dao.dart';

// ignore_for_file: type=lint
mixin _$BudgetMonthsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTableTable get categoriesTable => attachedDatabase.categoriesTable;
  $BudgetMonthsTableTable get budgetMonthsTable =>
      attachedDatabase.budgetMonthsTable;
  BudgetMonthsDaoManager get managers => BudgetMonthsDaoManager(this);
}

class BudgetMonthsDaoManager {
  final _$BudgetMonthsDaoMixin _db;
  BudgetMonthsDaoManager(this._db);
  $$CategoriesTableTableTableManager get categoriesTable =>
      $$CategoriesTableTableTableManager(
        _db.attachedDatabase,
        _db.categoriesTable,
      );
  $$BudgetMonthsTableTableTableManager get budgetMonthsTable =>
      $$BudgetMonthsTableTableTableManager(
        _db.attachedDatabase,
        _db.budgetMonthsTable,
      );
}
