import 'package:drift/drift.dart';

import '../../domain/entities/transaction.dart';
import '../../domain/entities/year_month.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../local/app_database.dart';
import '../local/daos/transactions_dao.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionsDao _dao;

  const TransactionRepositoryImpl(this._dao);

  @override
  Future<void> save(Transaction transaction) =>
      _dao.upsertTransaction(_toCompanion(transaction));

  @override
  Future<Transaction?> findById(String id) async {
    final row = await _dao.findById(id);
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<Transaction>> findAll() async =>
      (await _dao.findAll()).map(_toEntity).toList();

  @override
  Future<List<Transaction>> findByMonth(YearMonth month) async =>
      (await _dao.findByMonth(month)).map(_toEntity).toList();

  @override
  Future<List<Transaction>> findByCategory(
    String categoryId,
    YearMonth month,
  ) async => (await _dao.findByCategoryAndMonth(
    categoryId,
    month,
  )).map(_toEntity).toList();

  @override
  Future<int> sumIncomeUpToMonth(YearMonth month) =>
      _dao.sumIncomeUpToMonth(month);

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  TransactionsTableCompanion _toCompanion(Transaction transaction) =>
      TransactionsTableCompanion(
        id: Value(transaction.id),
        accountId: Value(transaction.accountId),
        categoryId: Value(transaction.categoryId),
        amount: Value(transaction.amount),
        date: Value(transaction.date),
        payee: Value(transaction.payee),
        memo: Value(transaction.memo),
        isCleared: Value(transaction.isCleared),
      );

  Transaction _toEntity(TransactionRow row) => Transaction(
    id: row.id,
    accountId: row.accountId,
    categoryId: row.categoryId,
    amount: row.amount,
    date: row.date,
    payee: row.payee,
    memo: row.memo,
    isCleared: row.isCleared,
  );
}
