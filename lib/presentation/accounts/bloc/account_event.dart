part of 'account_bloc.dart';

sealed class AccountEvent {
  const AccountEvent();
}

/// (Re)loads the account list with up-to-date balances.
class AccountsRequested extends AccountEvent {
  const AccountsRequested();
}

/// Creates a new account, optionally recording an opening-balance
/// transaction (see [CreateAccount]).
class AccountCreated extends AccountEvent {
  final String name;
  final AccountType type;
  final int openingBalance;

  const AccountCreated({
    required this.name,
    required this.type,
    this.openingBalance = 0,
  });

  @override
  bool operator ==(Object other) =>
      other is AccountCreated &&
      name == other.name &&
      type == other.type &&
      openingBalance == other.openingBalance;

  @override
  int get hashCode => Object.hash(name, type, openingBalance);
}

class AccountUpdated extends AccountEvent {
  final Account account;

  const AccountUpdated(this.account);

  @override
  bool operator ==(Object other) =>
      other is AccountUpdated && account == other.account;

  @override
  int get hashCode => account.hashCode;
}

class AccountDeleted extends AccountEvent {
  final String accountId;

  const AccountDeleted(this.accountId);

  @override
  bool operator ==(Object other) =>
      other is AccountDeleted && accountId == other.accountId;

  @override
  int get hashCode => accountId.hashCode;
}
