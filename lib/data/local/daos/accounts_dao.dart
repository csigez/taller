import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/accounts_table.dart';

part 'accounts_dao.g.dart';

@DriftAccessor(tables: [AccountsTable])
class AccountsDao extends DatabaseAccessor<AppDatabase>
    with _$AccountsDaoMixin {
  AccountsDao(super.db);

  Future<void> upsertAccount(Insertable<AccountRow> entry) =>
      into(accountsTable).insertOnConflictUpdate(entry);

  Future<AccountRow?> findById(String id) =>
      (select(accountsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<AccountRow>> findAll() => select(accountsTable).get();

  Future<void> deleteById(String id) =>
      (delete(accountsTable)..where((t) => t.id.equals(id))).go();
}
