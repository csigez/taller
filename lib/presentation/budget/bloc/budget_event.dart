part of 'budget_bloc.dart';

sealed class BudgetEvent {
  const BudgetEvent();
}

/// Loads (or reloads) the budget overview for an explicit month.
class BudgetMonthRequested extends BudgetEvent {
  final YearMonth month;

  const BudgetMonthRequested(this.month);

  @override
  bool operator ==(Object other) =>
      other is BudgetMonthRequested && month == other.month;

  @override
  int get hashCode => month.hashCode;
}

/// Moves to the month after the currently displayed one.
class BudgetNextMonthRequested extends BudgetEvent {
  const BudgetNextMonthRequested();
}

/// Moves to the month before the currently displayed one.
class BudgetPreviousMonthRequested extends BudgetEvent {
  const BudgetPreviousMonthRequested();
}

/// Assigns [amount] HUF to [categoryId] in the currently displayed month.
class BudgetMoneyAssigned extends BudgetEvent {
  final String categoryId;
  final int amount;

  const BudgetMoneyAssigned({required this.categoryId, required this.amount});

  @override
  bool operator ==(Object other) =>
      other is BudgetMoneyAssigned &&
      categoryId == other.categoryId &&
      amount == other.amount;

  @override
  int get hashCode => Object.hash(categoryId, amount);
}
