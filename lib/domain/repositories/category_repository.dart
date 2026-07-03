import '../entities/category.dart';

abstract class CategoryRepository {
  Future<void> save(Category category);
  Future<Category?> findById(String id);
  Future<List<Category>> findAll();
  Future<void> delete(String id);
}
