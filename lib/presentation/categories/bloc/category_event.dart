part of 'category_bloc.dart';

sealed class CategoryEvent {
  const CategoryEvent();
}

/// (Re)loads the full category list.
class CategoriesRequested extends CategoryEvent {
  const CategoriesRequested();
}

class CategoryCreated extends CategoryEvent {
  final Category category;

  const CategoryCreated(this.category);

  @override
  bool operator ==(Object other) =>
      other is CategoryCreated && category == other.category;

  @override
  int get hashCode => category.hashCode;
}

class CategoryUpdated extends CategoryEvent {
  final Category category;

  const CategoryUpdated(this.category);

  @override
  bool operator ==(Object other) =>
      other is CategoryUpdated && category == other.category;

  @override
  int get hashCode => category.hashCode;
}

class CategoryDeleted extends CategoryEvent {
  final String categoryId;

  const CategoryDeleted(this.categoryId);

  @override
  bool operator ==(Object other) =>
      other is CategoryDeleted && categoryId == other.categoryId;

  @override
  int get hashCode => categoryId.hashCode;
}
