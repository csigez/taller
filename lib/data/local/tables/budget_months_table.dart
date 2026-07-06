import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Havi kategória-előirányzat. Kulcs: (year, month, categoryId) — ez tükrözi
/// a domain [BudgetRepository]-ben leírt upsert-szemantikát
/// (kategóriánként és hónaponként egy sor).
@DataClassName('BudgetMonthRow')
@TableIndex(name: 'budget_months_month_idx', columns: {#year, #month})
class BudgetMonthsTable extends Table {
  @override
  String get tableName => 'budget_months';

  IntColumn get year => integer()();
  IntColumn get month => integer()();
  TextColumn get categoryId =>
      text().references(CategoriesTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get assignedAmount => integer()();

  @override
  Set<Column> get primaryKey => {year, month, categoryId};
}
