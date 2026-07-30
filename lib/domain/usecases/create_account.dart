import 'package:uuid/uuid.dart';

import '../entities/account.dart';
import '../entities/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';

/// Creates an account and, if [openingBalance] is non-zero, records it as an
/// opening-balance transaction — mirrors YNAB's "starting balance" concept
/// instead of storing a separate mutable balance field on [Account].
class CreateAccount {
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;
  final Uuid _uuid;

  CreateAccount({
    required this.accountRepository,
    required this.transactionRepository,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  Future<Account> call({
    required String name,
    required AccountType type,
    int openingBalance = 0,
  }) async {
    final account = Account(id: _uuid.v4(), name: name, type: type);
    await accountRepository.save(account);

    if (openingBalance != 0) {
      await transactionRepository.save(
        Transaction(
          id: _uuid.v4(),
          accountId: account.id,
          amount: openingBalance,
          date: DateTime.now(),
          payee: 'Nyitóegyenleg',
          isCleared: true,
        ),
      );
    }

    return account;
  }
}
