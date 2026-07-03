import 'year_month.dart';

class BudgetMonth {
  final YearMonth month;
  final String categoryId;
  final int assignedAmount; // HUF

  const BudgetMonth({
    required this.month,
    required this.categoryId,
    required this.assignedAmount,
  });

  @override
  bool operator ==(Object other) =>
      other is BudgetMonth &&
      month == other.month &&
      categoryId == other.categoryId &&
      assignedAmount == other.assignedAmount;

  @override
  int get hashCode => Object.hash(month, categoryId, assignedAmount);
}
