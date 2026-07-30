import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/budget_month.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/repositories/account_repository.dart';
import 'package:taller/domain/repositories/budget_repository.dart';
import 'package:taller/domain/repositories/category_repository.dart';
import 'package:taller/domain/repositories/transaction_repository.dart';

class FakeAccountRepository implements AccountRepository {
  final Map<String, Account> _store = {};

  /// When set, every method throws this instead of touching [_store] —
  /// lets bloc_test drive the error branch without a real failing DB.
  Exception? errorToThrow;

  @override
  Future<void> save(Account account) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store[account.id] = account;
  }

  @override
  Future<Account?> findById(String id) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store[id];
  }

  @override
  Future<List<Account>> findAll() async {
    if (errorToThrow != null) throw errorToThrow!;
    return List.unmodifiable(_store.values);
  }

  @override
  Future<void> delete(String id) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store.remove(id);
  }
}

class FakeCategoryRepository implements CategoryRepository {
  final Map<String, Category> _store = {};

  Exception? errorToThrow;

  @override
  Future<void> save(Category category) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store[category.id] = category;
  }

  @override
  Future<Category?> findById(String id) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store[id];
  }

  @override
  Future<List<Category>> findAll() async {
    if (errorToThrow != null) throw errorToThrow!;
    return List.unmodifiable(_store.values);
  }

  @override
  Future<void> delete(String id) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store.remove(id);
  }
}

class FakeTransactionRepository implements TransactionRepository {
  final Map<String, Transaction> _store = {};

  Exception? errorToThrow;

  @override
  Future<void> save(Transaction transaction) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store[transaction.id] = transaction;
  }

  @override
  Future<Transaction?> findById(String id) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store[id];
  }

  @override
  Future<List<Transaction>> findAll() async {
    if (errorToThrow != null) throw errorToThrow!;
    return List.unmodifiable(_store.values);
  }

  @override
  Future<List<Transaction>> findByMonth(YearMonth month) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .where((t) => YearMonth.fromDateTime(t.date) == month)
        .toList();
  }

  @override
  Future<List<Transaction>> findByCategory(
    String categoryId,
    YearMonth month,
  ) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .where(
          (t) =>
              t.categoryId == categoryId &&
              YearMonth.fromDateTime(t.date) == month,
        )
        .toList();
  }

  @override
  Future<int> sumIncomeUpToMonth(YearMonth month) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .where(
          (t) =>
              t.amount > 0 &&
              YearMonth.fromDateTime(t.date).isAtOrBefore(month),
        )
        .fold<int>(0, (sum, t) => sum + t.amount);
  }

  @override
  Future<void> delete(String id) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store.remove(id);
  }
}

class FakeBudgetRepository implements BudgetRepository {
  // Dart 3 records as composite key — structural equality works correctly.
  final Map<(YearMonth, String), BudgetMonth> _store = {};

  Exception? errorToThrow;

  @override
  Future<void> save(BudgetMonth budgetMonth) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store[(budgetMonth.month, budgetMonth.categoryId)] = budgetMonth;
  }

  @override
  Future<BudgetMonth?> findByCategoryAndMonth(
    String categoryId,
    YearMonth month,
  ) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store[(month, categoryId)];
  }

  @override
  Future<List<BudgetMonth>> findByMonth(YearMonth month) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values.where((bm) => bm.month == month).toList();
  }

  @override
  Future<int> sumAssignedUpToMonth(YearMonth month) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _store.values
        .where((bm) => bm.month.isAtOrBefore(month))
        .fold<int>(0, (sum, bm) => sum + bm.assignedAmount);
  }

  @override
  Future<void> delete(String categoryId, YearMonth month) async {
    if (errorToThrow != null) throw errorToThrow!;
    _store.remove((month, categoryId));
  }
}
