part of 'account_bloc.dart';

sealed class AccountState {
  const AccountState();
}

class AccountLoading extends AccountState {
  const AccountLoading();
}

class AccountLoaded extends AccountState {
  final List<AccountSummary> accounts;

  const AccountLoaded(this.accounts);

  @override
  bool operator ==(Object other) {
    if (other is! AccountLoaded) return false;
    if (accounts.length != other.accounts.length) return false;
    for (var i = 0; i < accounts.length; i++) {
      if (accounts[i] != other.accounts[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(accounts);
}

class AccountError extends AccountState {
  final String message;

  const AccountError(this.message);

  @override
  bool operator ==(Object other) =>
      other is AccountError && message == other.message;

  @override
  int get hashCode => message.hashCode;
}
