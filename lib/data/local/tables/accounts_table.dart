import 'package:drift/drift.dart';

import '../../../domain/entities/account.dart';

/// Az [AccountType] enumot szövegként (az enum nevét) tároljuk az
/// adatbázisban, hogy a séma olvasható maradjon és a enum sorrendjének
/// változtatása se törje el a meglévő adatokat.
class AccountTypeConverter extends TypeConverter<AccountType, String> {
  const AccountTypeConverter();

  @override
  AccountType fromSql(String fromDb) => AccountType.values.byName(fromDb);

  @override
  String toSql(AccountType value) => value.name;
}

@DataClassName('AccountRow')
class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text().map(const AccountTypeConverter())();

  @override
  Set<Column> get primaryKey => {id};
}
