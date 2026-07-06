import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/data/local/dev_seed.dart';
import 'package:taller/data/repositories/account_repository_impl.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/data/repositories/transaction_repository_impl.dart';

void main() {
  test(
    'seedDevDatabase feltölti az adatbázist manuális teszteléshez',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await seedDevDatabase(db);

      expect(await AccountRepositoryImpl(db.accountsDao).findAll(), isNotEmpty);
      expect(
        await CategoryRepositoryImpl(db.categoriesDao).findAll(),
        isNotEmpty,
      );
      expect(
        await TransactionRepositoryImpl(db.transactionsDao).findAll(),
        isNotEmpty,
      );
    },
  );
}
