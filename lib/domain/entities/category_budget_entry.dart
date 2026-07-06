import 'category.dart';

class CategoryBudgetEntry {
  final Category category;
  final int assigned;
  final int
  activity; // sum of transaction amounts for the month (negative = net spending)

  const CategoryBudgetEntry({
    required this.category,
    required this.assigned,
    required this.activity,
  });

  int get available => assigned + activity;
}
