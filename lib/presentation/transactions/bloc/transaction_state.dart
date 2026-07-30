part of 'transaction_bloc.dart';

sealed class TransactionState {
  const TransactionState();
}

class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  final TransactionFilter filter;

  const TransactionLoaded({required this.transactions, required this.filter});

  @override
  bool operator ==(Object other) {
    if (other is! TransactionLoaded) return false;
    if (filter != other.filter) return false;
    if (transactions.length != other.transactions.length) return false;
    for (var i = 0; i < transactions.length; i++) {
      if (transactions[i] != other.transactions[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(filter, Object.hashAll(transactions));
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  bool operator ==(Object other) =>
      other is TransactionError && message == other.message;

  @override
  int get hashCode => message.hashCode;
}
