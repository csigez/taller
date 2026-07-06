import 'package:drift/drift.dart';

import '../../../domain/entities/year_month.dart';
import '../app_database.dart';
import '../tables/transactions_table.dart';

part 'transactions_dao.g.dart';

@DriftAccessor(tables: [TransactionsTable])
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  Future<void> upsertTransaction(Insertable<TransactionRow> entry) =>
      into(transactionsTable).insertOnConflictUpdate(entry);

  Future<TransactionRow?> findById(String id) => (select(
    transactionsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<TransactionRow>> findAll() => select(transactionsTable).get();

  Future<List<TransactionRow>> findByMonth(YearMonth month) {
    final (start, end) = _monthBounds(month);
    return (select(transactionsTable)..where(
          (t) =>
              t.date.isBiggerOrEqualValue(start) &
              t.date.isSmallerThanValue(end),
        ))
        .get();
  }

  Future<List<TransactionRow>> findByCategoryAndMonth(
    String categoryId,
    YearMonth month,
  ) {
    final (start, end) = _monthBounds(month);
    return (select(transactionsTable)..where(
          (t) =>
              t.categoryId.equals(categoryId) &
              t.date.isBiggerOrEqualValue(start) &
              t.date.isSmallerThanValue(end),
        ))
        .get();
  }

  /// A [month]-ig (bezárólag) bekönyvelt bevételek (pozitív összegű
  /// tranzakciók) összege — a "Ready to assign" számításhoz kell.
  Future<int> sumIncomeUpToMonth(YearMonth month) async {
    final cutoffExclusive = DateTime(month.year, month.month + 1, 1);
    final sumExpr = transactionsTable.amount.sum();
    final query = selectOnly(transactionsTable)
      ..addColumns([sumExpr])
      ..where(
        transactionsTable.amount.isBiggerThanValue(0) &
            transactionsTable.date.isSmallerThanValue(cutoffExclusive),
      );
    final row = await query.getSingle();
    return row.read(sumExpr) ?? 0;
  }

  /// Havi összesítés kategóriánként: az adott hónapban bekönyvelt
  /// tranzakciók összegét adja vissza kategória szerint csoportosítva.
  /// A kategorizálatlan (categoryId == null) tranzakciókat nem tartalmazza.
  Future<Map<String, int>> sumActivityByCategoryForMonth(
    YearMonth month,
  ) async {
    final (start, end) = _monthBounds(month);
    final sumExpr = transactionsTable.amount.sum();
    final query = selectOnly(transactionsTable)
      ..addColumns([transactionsTable.categoryId, sumExpr])
      ..where(
        transactionsTable.categoryId.isNotNull() &
            transactionsTable.date.isBiggerOrEqualValue(start) &
            transactionsTable.date.isSmallerThanValue(end),
      )
      ..groupBy([transactionsTable.categoryId]);

    final rows = await query.get();
    return {
      for (final row in rows)
        row.read(transactionsTable.categoryId)!: row.read(sumExpr) ?? 0,
    };
  }

  Future<void> deleteById(String id) =>
      (delete(transactionsTable)..where((t) => t.id.equals(id))).go();

  (DateTime, DateTime) _monthBounds(YearMonth month) => (
    DateTime(month.year, month.month, 1),
    DateTime(month.year, month.month + 1, 1),
  );
}
