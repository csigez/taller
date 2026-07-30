part of 'budget_bloc.dart';

sealed class BudgetState {
  const BudgetState();
}

class BudgetLoading extends BudgetState {
  const BudgetLoading();
}

class BudgetLoaded extends BudgetState {
  final YearMonth month;
  final List<CategoryBudgetEntry> entries;
  final int readyToAssign;

  const BudgetLoaded({
    required this.month,
    required this.entries,
    required this.readyToAssign,
  });

  @override
  bool operator ==(Object other) {
    if (other is! BudgetLoaded) return false;
    if (month != other.month) return false;
    if (readyToAssign != other.readyToAssign) return false;
    if (entries.length != other.entries.length) return false;
    for (var i = 0; i < entries.length; i++) {
      final a = entries[i];
      final b = other.entries[i];
      if (a.category != b.category ||
          a.assigned != b.assigned ||
          a.activity != b.activity) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    month,
    readyToAssign,
    Object.hashAll(
      entries.map((e) => Object.hash(e.category, e.assigned, e.activity)),
    ),
  );
}

class BudgetError extends BudgetState {
  final String message;

  const BudgetError(this.message);

  @override
  bool operator ==(Object other) =>
      other is BudgetError && message == other.message;

  @override
  int get hashCode => message.hashCode;
}
