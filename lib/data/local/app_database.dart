import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/account.dart';
import 'daos/accounts_dao.dart';
import 'daos/budget_months_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/transactions_dao.dart';
import 'tables/accounts_table.dart';
import 'tables/budget_months_table.dart';
import 'tables/categories_table.dart';
import 'tables/transactions_table.dart';

part 'app_database.g.dart';

/// A helyi SQLite adatbázis belépési pontja.
@DriftDatabase(
  tables: [
    AccountsTable,
    CategoriesTable,
    BudgetMonthsTable,
    TransactionsTable,
  ],
  daos: [AccountsDao, CategoriesDao, BudgetMonthsDao, TransactionsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Tesztekhez: tetszőleges [QueryExecutor] (pl. in-memory) átadható,
  /// hogy ne kelljen valós fájlrendszeri adatbázist létrehozni.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
  );

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'taller.sqlite'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
