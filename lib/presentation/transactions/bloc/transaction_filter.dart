part of 'transaction_bloc.dart';

/// Describes which subset of transactions a [TransactionLoaded] state holds,
/// so a CRUD event knows how to refresh the list afterwards.
sealed class TransactionFilter {
  const TransactionFilter();
}

class AllTransactionsFilter extends TransactionFilter {
  const AllTransactionsFilter();

  @override
  bool operator ==(Object other) => other is AllTransactionsFilter;

  @override
  int get hashCode => runtimeType.hashCode;
}

class AccountTransactionsFilter extends TransactionFilter {
  final String accountId;

  const AccountTransactionsFilter(this.accountId);

  @override
  bool operator ==(Object other) =>
      other is AccountTransactionsFilter && accountId == other.accountId;

  @override
  int get hashCode => accountId.hashCode;
}

class CategoryTransactionsFilter extends TransactionFilter {
  final String categoryId;
  final YearMonth month;

  const CategoryTransactionsFilter({
    required this.categoryId,
    required this.month,
  });

  @override
  bool operator ==(Object other) =>
      other is CategoryTransactionsFilter &&
      categoryId == other.categoryId &&
      month == other.month;

  @override
  int get hashCode => Object.hash(categoryId, month);
}
