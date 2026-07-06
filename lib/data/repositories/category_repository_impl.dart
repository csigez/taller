import 'package:drift/drift.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../local/app_database.dart';
import '../local/daos/categories_dao.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoriesDao _dao;

  const CategoryRepositoryImpl(this._dao);

  @override
  Future<void> save(Category category) =>
      _dao.upsertCategory(_toCompanion(category));

  @override
  Future<Category?> findById(String id) async {
    final row = await _dao.findById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<Category>> findAll() async =>
      (await _dao.findAll()).map(_toEntity).toList();

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  CategoriesTableCompanion _toCompanion(Category category) =>
      CategoriesTableCompanion(
        id: Value(category.id),
        name: Value(category.name),
        groupName: Value(category.groupName),
      );

  Category _toEntity(CategoryRow row) =>
      Category(id: row.id, name: row.name, groupName: row.groupName);
}
