import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/account_repository_impl.dart';
import '../../../data/repositories/transaction_repository_impl.dart';
import '../../../domain/entities/account_summary.dart';
import '../../../domain/usecases/create_account.dart';
import '../../../domain/usecases/get_accounts_overview.dart';
import '../account_type_label.dart';
import '../bloc/account_bloc.dart';
import 'account_form_sheet.dart';

/// Fiókok lista képernyő — a BLoC-ot itt szereljük össze a valós Drift
/// adatbázisból, hogy a widget fa lejjebb csak az [AccountBloc]-ot lássa.
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = context.read<AppDatabase>();
    return BlocProvider(
      create: (_) {
        final accountRepository = AccountRepositoryImpl(database.accountsDao);
        final transactionRepository = TransactionRepositoryImpl(
          database.transactionsDao,
        );
        return AccountBloc(
          accountRepository: accountRepository,
          getAccountsOverview: GetAccountsOverview(
            accountRepository: accountRepository,
            transactionRepository: transactionRepository,
          ),
          createAccount: CreateAccount(
            accountRepository: accountRepository,
            transactionRepository: transactionRepository,
          ),
        )..add(const AccountsRequested());
      },
      child: const _AccountsView(),
    );
  }
}

class _AccountsView extends StatelessWidget {
  const _AccountsView();

  Future<void> _confirmDelete(BuildContext context, AccountSummary summary) async {
    final bloc = context.read<AccountBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteAccountTitle),
        content: Text(
          context.l10n.deleteAccountConfirm(summary.account.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      bloc.add(AccountDeleted(summary.account.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.accountsTitle)),
      body: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, state) {
          return switch (state) {
            AccountLoading() => const Center(child: CircularProgressIndicator()),
            AccountError(:final message) => Center(
              child: Text(context.l10n.errorWithMessage(message)),
            ),
            AccountLoaded(accounts: []) => const _EmptyState(),
            AccountLoaded(:final accounts) => ListView.builder(
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final summary = accounts[index];
                return ListTile(
                  title: Text(summary.account.name),
                  subtitle: Text(summary.account.type.label(context.l10n)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(AppFormatters.formatHuf(summary.balance)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: context.l10n.delete,
                        onPressed: () => _confirmDelete(context, summary),
                      ),
                    ],
                  ),
                  onTap: () => AccountFormSheet.show(
                    context,
                    existing: summary.account,
                  ),
                );
              },
            ),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => AccountFormSheet.show(context),
        tooltip: context.l10n.newAccount,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.l10n.accountsEmpty,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
