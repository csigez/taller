import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/account_summary.dart';
import '../../../domain/repositories/account_repository.dart';
import '../../../domain/usecases/create_account.dart';
import '../../../domain/usecases/get_accounts_overview.dart';

part 'account_event.dart';
part 'account_state.dart';

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final AccountRepository accountRepository;
  final GetAccountsOverview getAccountsOverview;
  final CreateAccount createAccount;

  AccountBloc({
    required this.accountRepository,
    required this.getAccountsOverview,
    required this.createAccount,
  }) : super(const AccountLoading()) {
    // A single registration (rather than one per event subtype) plus
    // `sequential()` guarantees every event — regardless of kind — is
    // handled one at a time, in arrival order.
    on<AccountEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(AccountEvent event, Emitter<AccountState> emit) async {
    switch (event) {
      case AccountsRequested():
        await _load(emit);
      case AccountCreated(:final name, :final type, :final openingBalance):
        await _mutate(
          emit,
          () => createAccount(
            name: name,
            type: type,
            openingBalance: openingBalance,
          ),
        );
      case AccountUpdated(:final account):
        await _mutate(emit, () => accountRepository.save(account));
      case AccountDeleted(:final accountId):
        await _mutate(emit, () => accountRepository.delete(accountId));
    }
  }

  Future<void> _mutate(
    Emitter<AccountState> emit,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      emit(AccountError(e.toString()));
      return;
    }
    await _load(emit);
  }

  Future<void> _load(Emitter<AccountState> emit) async {
    emit(const AccountLoading());
    try {
      final accounts = await getAccountsOverview();
      emit(AccountLoaded(accounts));
    } catch (e) {
      emit(AccountError(e.toString()));
    }
  }
}
