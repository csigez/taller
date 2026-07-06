import '../entities/transaction.dart';
import '../entities/year_month.dart';

abstract class TransactionRepository {
  Future<void> save(Transaction transaction);
  Future<Transaction?> findById(String id);
  Future<List<Transaction>> findAll();
  Future<List<Transaction>> findByMonth(YearMonth month);
  Future<List<Transaction>> findByCategory(String categoryId, YearMonth month);

  /// Returns the sum of all positive (income) transaction amounts in months ≤ [month].
  Future<int> sumIncomeUpToMonth(YearMonth month);
  Future<void> delete(String id);
}
