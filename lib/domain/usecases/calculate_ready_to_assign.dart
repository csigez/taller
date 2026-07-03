import '../entities/year_month.dart';
import '../repositories/budget_repository.dart';
import '../repositories/transaction_repository.dart';

class CalculateReadyToAssign {
  final TransactionRepository transactionRepository;
  final BudgetRepository budgetRepository;

  const CalculateReadyToAssign({
    required this.transactionRepository,
    required this.budgetRepository,
  });

  Future<int> call(YearMonth month) async {
    final totalIncome = await transactionRepository.sumIncomeUpToMonth(month);
    final totalAssigned = await budgetRepository.sumAssignedUpToMonth(month);
    return totalIncome - totalAssigned;
  }
}
