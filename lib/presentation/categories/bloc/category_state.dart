part of 'category_bloc.dart';

sealed class CategoryState {
  const CategoryState();
}

class CategoryLoading extends CategoryState {
  const CategoryLoading();
}

class CategoryLoaded extends CategoryState {
  final List<Category> categories;

  const CategoryLoaded(this.categories);

  @override
  bool operator ==(Object other) {
    if (other is! CategoryLoaded) return false;
    if (categories.length != other.categories.length) return false;
    for (var i = 0; i < categories.length; i++) {
      if (categories[i] != other.categories[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(categories);
}

class CategoryError extends CategoryState {
  final String message;

  const CategoryError(this.message);

  @override
  bool operator ==(Object other) =>
      other is CategoryError && message == other.message;

  @override
  int get hashCode => message.hashCode;
}
