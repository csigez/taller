import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/categories_table.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [CategoriesTable])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Future<void> upsertCategory(Insertable<CategoryRow> entry) =>
      into(categoriesTable).insertOnConflictUpdate(entry);

  Future<CategoryRow?> findById(String id) => (select(
    categoriesTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<CategoryRow>> findAll() => select(categoriesTable).get();

  Future<void> deleteById(String id) =>
      (delete(categoriesTable)..where((t) => t.id.equals(id))).go();
}
