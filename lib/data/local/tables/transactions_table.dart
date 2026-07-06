import 'package:drift/drift.dart';

import 'accounts_table.dart';
import 'categories_table.dart';

/// A tranzakció fiókja (accountId) törléskor kaszkádban törlődik — egy fiók
/// megszüntetése értelemszerűen a hozzá tartozó tranzakciókat is eltünteti.
/// A kategória (categoryId) törléskor viszont csak null-ra áll, hogy a
/// tranzakció (és a pénzügyi történet) megmaradjon, csak kategorizálatlanná
/// váljon — ez tükrözi a domain [Transaction.categoryId] "null = uncategorized"
/// szemantikáját.
@DataClassName('TransactionRow')
@TableIndex(name: 'transactions_category_idx', columns: {#categoryId})
@TableIndex(name: 'transactions_account_idx', columns: {#accountId})
@TableIndex(name: 'transactions_date_idx', columns: {#date})
class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();
  TextColumn get accountId =>
      text().references(AccountsTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId => text().nullable().references(
    CategoriesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get payee => text()();
  TextColumn get memo => text().withDefault(const Constant(''))();
  BoolColumn get isCleared => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
