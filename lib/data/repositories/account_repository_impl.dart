import 'package:drift/drift.dart';

import '../../domain/entities/account.dart';
import '../../domain/repositories/account_repository.dart';
import '../local/app_database.dart';
import '../local/daos/accounts_dao.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountsDao _dao;

  const AccountRepositoryImpl(this._dao);

  @override
  Future<void> save(Account account) =>
      _dao.upsertAccount(_toCompanion(account));

  @override
  Future<Account?> findById(String id) async {
    final row = await _dao.findById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<Account>> findAll() async =>
      (await _dao.findAll()).map(_toEntity).toList();

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  AccountsTableCompanion _toCompanion(Account account) =>
      AccountsTableCompanion(
        id: Value(account.id),
        name: Value(account.name),
        type: Value(account.type),
      );

  Account _toEntity(AccountRow row) =>
      Account(id: row.id, name: row.name, type: row.type);
}
