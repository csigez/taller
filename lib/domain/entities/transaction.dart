import 'year_month.dart';

class Transaction {
  final String id;
  final String accountId;
  final String? categoryId; // null = uncategorized
  final int amount; // HUF; positive = income, negative = expense
  final DateTime date;
  final String payee;
  final String memo;
  final bool isCleared;

  const Transaction({
    required this.id,
    required this.accountId,
    this.categoryId,
    required this.amount,
    required this.date,
    required this.payee,
    this.memo = '',
    this.isCleared = false,
  });

  YearMonth get yearMonth => YearMonth.fromDateTime(date);

  @override
  bool operator ==(Object other) =>
      other is Transaction &&
      id == other.id &&
      accountId == other.accountId &&
      categoryId == other.categoryId &&
      amount == other.amount &&
      date == other.date &&
      payee == other.payee &&
      memo == other.memo &&
      isCleared == other.isCleared;

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    categoryId,
    amount,
    date,
    payee,
    memo,
    isCleared,
  );
}
