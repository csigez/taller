import 'account.dart';

/// An account paired with its current balance (sum of all its transactions).
class AccountSummary {
  final Account account;
  final int balance;

  const AccountSummary({required this.account, required this.balance});

  @override
  bool operator ==(Object other) =>
      other is AccountSummary &&
      account == other.account &&
      balance == other.balance;

  @override
  int get hashCode => Object.hash(account, balance);
}
