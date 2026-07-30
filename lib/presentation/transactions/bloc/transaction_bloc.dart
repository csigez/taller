import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/entities/year_month.dart';
import '../../../domain/repositories/transaction_repository.dart';

part 'transaction_event.dart';
part 'transaction_filter.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository _repository;

  TransactionFilter _currentFilter = const AllTransactionsFilter();

  TransactionBloc(this._repository) : super(const TransactionLoading()) {
    on<TransactionEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(
    TransactionEvent event,
    Emitter<TransactionState> emit,
  ) async {
    switch (event) {
      case TransactionsRequested(:final filter):
        _currentFilter = filter;
        await _load(emit);
      case TransactionCreated(:final transaction):
        await _mutate(emit, () => _repository.save(transaction));
      case TransactionUpdated(:final transaction):
        await _mutate(emit, () => _repository.save(transaction));
      case TransactionDeleted(:final transactionId):
        await _mutate(emit, () => _repository.delete(transactionId));
    }
  }

  Future<void> _mutate(
    Emitter<TransactionState> emit,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      emit(TransactionError(e.toString()));
      return;
    }
    await _load(emit);
  }

  Future<void> _load(Emitter<TransactionState> emit) async {
    emit(const TransactionLoading());
    try {
      final filter = _currentFilter;
      final List<Transaction> transactions;
      if (filter is AccountTransactionsFilter) {
        final all = await _repository.findAll();
        transactions = all.where((t) => t.accountId == filter.accountId).toList();
      } else if (filter is CategoryTransactionsFilter) {
        transactions = await _repository.findByCategory(
          filter.categoryId,
          filter.month,
        );
      } else {
        transactions = await _repository.findAll();
      }
      emit(TransactionLoaded(transactions: transactions, filter: filter));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }
}
