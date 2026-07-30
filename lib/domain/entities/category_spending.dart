import 'category.dart';

/// Total spending of one category in a given month, as a positive amount.
/// A null [category] collects the uncategorized transactions.
class CategorySpending {
  final Category? category;
  final int spent;

  const CategorySpending({required this.category, required this.spent});

  @override
  bool operator ==(Object other) =>
      other is CategorySpending &&
      category == other.category &&
      spent == other.spent;

  @override
  int get hashCode => Object.hash(category, spent);
}
