import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class RecordTransaction {
  final TransactionRepository _transactionRepository;

  const RecordTransaction(this._transactionRepository);

  Future<void> call(Transaction transaction) async {
    await _transactionRepository.save(transaction);
  }
}
