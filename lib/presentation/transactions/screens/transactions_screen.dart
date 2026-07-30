import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/account_repository_impl.dart';
import '../../../data/repositories/category_repository_impl.dart';
import '../../../data/repositories/transaction_repository_impl.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/usecases/create_account.dart';
import '../../../domain/usecases/get_accounts_overview.dart';
import '../../accounts/bloc/account_bloc.dart';
import '../../categories/bloc/category_bloc.dart';
import '../bloc/transaction_bloc.dart';
import 'transaction_form_sheet.dart';

/// Tranzakció lista képernyő — fiók szerinti szűrés a BLoC-on keresztül,
/// kategória- és szabadszöveges szűrés lokálisan a widgetben (a repository
/// kategória-lekérdezése hónaphoz kötött, ami nem illik ehhez a listához).
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = context.read<AppDatabase>();
    final accountRepository = AccountRepositoryImpl(database.accountsDao);
    final transactionRepository = TransactionRepositoryImpl(
      database.transactionsDao,
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionBloc>(
          create: (_) => TransactionBloc(transactionRepository)
            ..add(const TransactionsRequested()),
        ),
        BlocProvider<AccountBloc>(
          create: (_) => AccountBloc(
            accountRepository: accountRepository,
            getAccountsOverview: GetAccountsOverview(
              accountRepository: accountRepository,
              transactionRepository: transactionRepository,
            ),
            createAccount: CreateAccount(
              accountRepository: accountRepository,
              transactionRepository: transactionRepository,
            ),
          )..add(const AccountsRequested()),
        ),
        BlocProvider<CategoryBloc>(
          create: (_) =>
              CategoryBloc(CategoryRepositoryImpl(database.categoriesDao))
                ..add(const CategoriesRequested()),
        ),
      ],
      child: const _TransactionsView(),
    );
  }
}

class _TransactionsView extends StatefulWidget {
  const _TransactionsView();

  @override
  State<_TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<_TransactionsView> {
  String? _accountId; // null = all accounts
  String? _categoryFilter; // null = all, '' = uncategorized, else category id
  bool _categoryFilterActive = false;
  String _searchQuery = '';

  List<Account> _accountsOf(AccountState state) => switch (state) {
    AccountLoaded(:final accounts) =>
      [for (final summary in accounts) summary.account],
    _ => const [],
  };

  List<Category> _categoriesOf(CategoryState state) => switch (state) {
    CategoryLoaded(:final categories) => categories,
    _ => const [],
  };

  void _onAccountFilterChanged(String? accountId) {
    setState(() => _accountId = accountId);
    context.read<TransactionBloc>().add(
      TransactionsRequested(
        accountId == null
            ? const AllTransactionsFilter()
            : AccountTransactionsFilter(accountId),
      ),
    );
  }

  List<Transaction> _applyLocalFilters(List<Transaction> transactions) {
    var result = List<Transaction>.from(transactions);
    if (_categoryFilterActive) {
      result = result
          .where(
            (t) => _categoryFilter == ''
                ? t.categoryId == null
                : t.categoryId == _categoryFilter,
          )
          .toList();
    }
    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result
          .where(
            (t) =>
                t.payee.toLowerCase().contains(query) ||
                t.memo.toLowerCase().contains(query),
          )
          .toList();
    }
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  Future<void> _openForm(BuildContext context, {Transaction? existing}) async {
    final accounts = _accountsOf(context.read<AccountBloc>().state);
    final categories = _categoriesOf(context.read<CategoryBloc>().state);
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.createAccountFirst)),
      );
      return;
    }
    await TransactionFormSheet.show(
      context,
      existing: existing,
      accounts: accounts,
      categories: categories,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.transactionsTitle)),
      body: Column(
        children: [
          _FilterBar(
            accountId: _accountId,
            categoryFilter: _categoryFilter,
            categoryFilterActive: _categoryFilterActive,
            onAccountChanged: _onAccountFilterChanged,
            onCategoryChanged: (active, value) => setState(() {
              _categoryFilterActive = active;
              _categoryFilter = value;
            }),
            onSearchChanged: (value) => setState(() => _searchQuery = value),
          ),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<TransactionBloc, TransactionState>(
              builder: (context, state) {
                return switch (state) {
                  TransactionLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  TransactionError(:final message) => Center(
                    child: Text(context.l10n.errorWithMessage(message)),
                  ),
                  TransactionLoaded(:final transactions) => _TransactionList(
                    transactions: _applyLocalFilters(transactions),
                    onEdit: (transaction) =>
                        _openForm(context, existing: transaction),
                  ),
                };
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: context.l10n.newTransaction,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final String? accountId;
  final String? categoryFilter;
  final bool categoryFilterActive;
  final ValueChanged<String?> onAccountChanged;
  final void Function(bool active, String? value) onCategoryChanged;
  final ValueChanged<String> onSearchChanged;

  const _FilterBar({
    required this.accountId,
    required this.categoryFilter,
    required this.categoryFilterActive,
    required this.onAccountChanged,
    required this.onCategoryChanged,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: BlocBuilder<AccountBloc, AccountState>(
                  builder: (context, state) {
                    final accounts = switch (state) {
                      AccountLoaded(:final accounts) =>
                        [for (final s in accounts) s.account],
                      _ => const <Account>[],
                    };
                    return DropdownButtonFormField<String?>(
                      key: const Key('account-filter'),
                      initialValue: accountId,
                      decoration: InputDecoration(
                        labelText: context.l10n.accountLabel,
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(context.l10n.allAccounts),
                        ),
                        ...accounts.map(
                          (account) => DropdownMenuItem<String?>(
                            value: account.id,
                            child: Text(
                              account.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: onAccountChanged,
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    final categories = switch (state) {
                      CategoryLoaded(:final categories) => categories,
                      _ => const <Category>[],
                    };
                    // Encode the tri-state filter into a single dropdown value:
                    // 'all' = no filtering, '' = uncategorized, else category id.
                    return DropdownButtonFormField<String>(
                      key: const Key('category-filter'),
                      initialValue:
                          categoryFilterActive ? (categoryFilter ?? '') : 'all',
                      decoration: InputDecoration(
                        labelText: context.l10n.categoryLabel,
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text(context.l10n.allCategories),
                        ),
                        DropdownMenuItem(
                          value: '',
                          child: Text(context.l10n.uncategorized),
                        ),
                        ...categories.map(
                          (category) => DropdownMenuItem(
                            value: category.id,
                            child: Text(
                              category.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) => value == 'all'
                          ? onCategoryChanged(false, null)
                          : onCategoryChanged(true, value),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('transaction-search'),
            decoration: InputDecoration(
              labelText: context.l10n.searchLabel,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
            onChanged: onSearchChanged,
          ),
        ],
      ),
    );
  }
}

class _TransactionList extends StatelessWidget {
  final List<Transaction> transactions;
  final ValueChanged<Transaction> onEdit;

  const _TransactionList({required this.transactions, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.transactionsEmpty,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final accountNames = switch (context.watch<AccountBloc>().state) {
      AccountLoaded(:final accounts) => {
        for (final summary in accounts)
          summary.account.id: summary.account.name,
      },
      _ => const <String, String>{},
    };
    final categoryNames = switch (context.watch<CategoryBloc>().state) {
      CategoryLoaded(:final categories) => {
        for (final category in categories) category.id: category.name,
      },
      _ => const <String, String>{},
    };

    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        return _TransactionTile(
          key: ValueKey(transaction.id),
          transaction: transaction,
          accountName:
              accountNames[transaction.accountId] ?? context.l10n.unknownAccount,
          categoryName: transaction.categoryId == null
              ? context.l10n.uncategorized
              : categoryNames[transaction.categoryId] ??
                    context.l10n.unknownCategory,
          onEdit: () => onEdit(transaction),
        );
      },
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final String accountName;
  final String categoryName;
  final VoidCallback onEdit;

  const _TransactionTile({
    super.key,
    required this.transaction,
    required this.accountName,
    required this.categoryName,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.amount > 0;

    return Dismissible(
      key: ValueKey('dismiss-${transaction.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(context.l10n.deleteTransactionTitle),
          content: Text(context.l10n.deleteTransactionConfirm),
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
      ),
      onDismissed: (_) => context.read<TransactionBloc>().add(
        TransactionDeleted(transaction.id),
      ),
      child: ListTile(
        title: Text(
          transaction.payee.isEmpty
              ? context.l10n.noPayee
              : transaction.payee,
        ),
        subtitle: Text(
          '${AppFormatters.formatDate(transaction.date)} • '
          '$accountName • $categoryName',
        ),
        trailing: Text(
          AppFormatters.formatHuf(transaction.amount),
          style: TextStyle(
            color: isIncome ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: onEdit,
      ),
    );
  }
}
