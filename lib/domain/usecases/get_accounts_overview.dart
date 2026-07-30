import '../entities/account_summary.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';

class GetAccountsOverview {
  final AccountRepository accountRepository;
  final TransactionRepository transactionRepository;

  const GetAccountsOverview({
    required this.accountRepository,
    required this.transactionRepository,
  });

  Future<List<AccountSummary>> call() async {
    final accounts = await accountRepository.findAll();
    final transactions = await transactionRepository.findAll();

    final balanceByAccount = <String, int>{};
    for (final t in transactions) {
      balanceByAccount[t.accountId] = (balanceByAccount[t.accountId] ?? 0) + t.amount;
    }

    return accounts
        .map(
          (account) => AccountSummary(
            account: account,
            balance: balanceByAccount[account.id] ?? 0,
          ),
        )
        .toList();
  }
}
