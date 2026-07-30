import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/account_repository_impl.dart';
import '../../../data/repositories/budget_repository_impl.dart';
import '../../../data/repositories/category_repository_impl.dart';
import '../../../data/repositories/transaction_repository_impl.dart';
import '../../../domain/entities/account.dart';
import '../../../domain/entities/category.dart';
import '../../../domain/entities/category_budget_entry.dart';
import '../../../domain/entities/year_month.dart';
import '../../../domain/usecases/assign_money_to_category.dart';
import '../../../domain/usecases/calculate_ready_to_assign.dart';
import '../../../domain/usecases/create_account.dart';
import '../../../domain/usecases/get_accounts_overview.dart';
import '../../../domain/usecases/get_monthly_budget_overview.dart';
import '../../accounts/bloc/account_bloc.dart';
import '../../budget/bloc/budget_bloc.dart';
import '../../budget/year_month_label.dart';
import '../../categories/bloc/category_bloc.dart';
import '../../transactions/bloc/transaction_bloc.dart';
import '../../transactions/screens/transaction_form_sheet.dart';

/// Havi áttekintő kezdőképernyő: beosztható pénz, túlköltött kategóriák,
/// gyors tranzakció-rögzítés.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = context.read<AppDatabase>();
    final accountRepository = AccountRepositoryImpl(database.accountsDao);
    final categoryRepository = CategoryRepositoryImpl(database.categoriesDao);
    final budgetRepository = BudgetRepositoryImpl(database.budgetMonthsDao);
    final transactionRepository = TransactionRepositoryImpl(
      database.transactionsDao,
    );
    final thisMonth = YearMonth.fromDateTime(DateTime.now());

    return MultiBlocProvider(
      providers: [
        BlocProvider<BudgetBloc>(
          create: (_) => BudgetBloc(
            getMonthlyBudgetOverview: GetMonthlyBudgetOverview(
              categoryRepository: categoryRepository,
              budgetRepository: budgetRepository,
              transactionRepository: transactionRepository,
            ),
            calculateReadyToAssign: CalculateReadyToAssign(
              transactionRepository: transactionRepository,
              budgetRepository: budgetRepository,
            ),
            assignMoneyToCategory: AssignMoneyToCategory(budgetRepository),
            initialMonth: thisMonth,
          )..add(BudgetMonthRequested(thisMonth)),
        ),
        BlocProvider<TransactionBloc>(
          create: (_) => TransactionBloc(transactionRepository),
        ),
        BlocProvider<AccountBloc>(
          // Not lazy: nothing on the dashboard builds against this bloc, but
          // the quick-add sheet needs the account list already loaded.
          lazy: false,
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
          lazy: false,
          create: (_) =>
              CategoryBloc(categoryRepository)..add(const CategoriesRequested()),
        ),
      ],
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  Future<void> _openQuickAdd(BuildContext context) async {
    final accountState = context.read<AccountBloc>().state;
    final categoryState = context.read<CategoryBloc>().state;
    final accounts = switch (accountState) {
      AccountLoaded(:final accounts) =>
        [for (final summary in accounts) summary.account],
      _ => const <Account>[],
    };
    final categories = switch (categoryState) {
      CategoryLoaded(:final categories) => categories,
      _ => const <Category>[],
    };
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.createAccountFirst)),
      );
      return;
    }
    await TransactionFormSheet.show(
      context,
      accounts: accounts,
      categories: categories,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      // A quick-added transaction changes the month's activity numbers —
      // reload the displayed month once the transaction bloc settles.
      listener: (context, state) {
        if (state is TransactionLoaded) {
          final budgetState = context.read<BudgetBloc>().state;
          if (budgetState is BudgetLoaded) {
            context.read<BudgetBloc>().add(
              BudgetMonthRequested(budgetState.month),
            );
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.dashboardTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: context.l10n.settingsTitle,
              onPressed: () => context.pushNamed('settings'),
            ),
          ],
        ),
        body: BlocBuilder<BudgetBloc, BudgetState>(
          builder: (context, state) {
            return switch (state) {
              BudgetLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              BudgetError(:final message) => Center(
                child: Text(context.l10n.errorWithMessage(message)),
              ),
              BudgetLoaded() => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _MonthNavigator(month: state.month),
                  const SizedBox(height: 8),
                  _ReadyToAssignCard(readyToAssign: state.readyToAssign),
                  const SizedBox(height: 16),
                  _OverspentCard(entries: state.entries),
                ],
              ),
            };
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _openQuickAdd(context),
          tooltip: context.l10n.newTransaction,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _MonthNavigator extends StatelessWidget {
  final YearMonth month;

  const _MonthNavigator({required this.month});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: context.l10n.previousMonth,
          onPressed: () => context.read<BudgetBloc>().add(
            const BudgetPreviousMonthRequested(),
          ),
        ),
        SizedBox(
          width: 160,
          child: Text(
            month.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          tooltip: context.l10n.nextMonth,
          onPressed: () => context.read<BudgetBloc>().add(
            const BudgetNextMonthRequested(),
          ),
        ),
      ],
    );
  }
}

class _ReadyToAssignCard extends StatelessWidget {
  final int readyToAssign;

  const _ReadyToAssignCard({required this.readyToAssign});

  @override
  Widget build(BuildContext context) {
    final color = readyToAssign < 0
        ? Colors.red
        : readyToAssign == 0
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Colors.green;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              context.l10n.readyToAssign,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              AppFormatters.formatHuf(readyToAssign),
              key: const Key('dashboard-ready-to-assign'),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverspentCard extends StatelessWidget {
  final List<CategoryBudgetEntry> entries;

  const _OverspentCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    final overspent = entries.where((e) => e.available < 0).toList()
      ..sort((a, b) => a.available.compareTo(b.available));
    final topThree = overspent.take(3).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.overspentCategoriesTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (topThree.isEmpty)
              Text(context.l10n.noOverspentCategories)
            else
              for (final entry in topThree)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          entry.category.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        AppFormatters.formatHuf(entry.available),
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
