part of 'transaction_bloc.dart';

sealed class TransactionEvent {
  const TransactionEvent();
}

/// (Re)loads transactions using [filter] (defaults to no filtering).
class TransactionsRequested extends TransactionEvent {
  final TransactionFilter filter;

  const TransactionsRequested([this.filter = const AllTransactionsFilter()]);

  @override
  bool operator ==(Object other) =>
      other is TransactionsRequested && filter == other.filter;

  @override
  int get hashCode => filter.hashCode;
}

class TransactionCreated extends TransactionEvent {
  final Transaction transaction;

  const TransactionCreated(this.transaction);

  @override
  bool operator ==(Object other) =>
      other is TransactionCreated && transaction == other.transaction;

  @override
  int get hashCode => transaction.hashCode;
}

class TransactionUpdated extends TransactionEvent {
  final Transaction transaction;

  const TransactionUpdated(this.transaction);

  @override
  bool operator ==(Object other) =>
      other is TransactionUpdated && transaction == other.transaction;

  @override
  int get hashCode => transaction.hashCode;
}

class TransactionDeleted extends TransactionEvent {
  final String transactionId;

  const TransactionDeleted(this.transactionId);

  @override
  bool operator ==(Object other) =>
      other is TransactionDeleted && transactionId == other.transactionId;

  @override
  int get hashCode => transactionId.hashCode;
}
