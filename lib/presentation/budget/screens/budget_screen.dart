import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/budget_repository_impl.dart';
import '../../../data/repositories/category_repository_impl.dart';
import '../../../data/repositories/transaction_repository_impl.dart';
import '../../../domain/entities/category_budget_entry.dart';
import '../../../domain/entities/year_month.dart';
import '../../../domain/usecases/assign_money_to_category.dart';
import '../../../domain/usecases/calculate_ready_to_assign.dart';
import '../../../domain/usecases/get_monthly_budget_overview.dart';
import '../../categories/bloc/category_bloc.dart';
import '../../categories/screens/category_form_sheet.dart';
import '../bloc/budget_bloc.dart';
import '../year_month_label.dart';

/// Havi büdzsé-tervezés képernyő — az app "szíve": itt látszik, mennyi pénz
/// van még beosztásra várva, és itt lehet kategóriákhoz pénzt rendelni.
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = context.read<AppDatabase>();
    final categoryRepository = CategoryRepositoryImpl(database.categoriesDao);
    final budgetRepository = BudgetRepositoryImpl(database.budgetMonthsDao);
    final transactionRepository = TransactionRepositoryImpl(
      database.transactionsDao,
    );
    final thisMonth = YearMonth.fromDateTime(DateTime.now());

    return MultiBlocProvider(
      providers: [
        BlocProvider<CategoryBloc>(
          create: (_) =>
              CategoryBloc(categoryRepository)..add(const CategoriesRequested()),
        ),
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
      ],
      child: const _BudgetView(),
    );
  }
}

class _BudgetView extends StatelessWidget {
  const _BudgetView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryBloc, CategoryState>(
      // A category create/edit/delete changes what GetMonthlyBudgetOverview
      // returns (new row, renamed row, or a row disappearing) — refresh the
      // currently displayed month so the two blocs stay in sync.
      listener: (context, state) {
        if (state is CategoryLoaded) {
          final budgetState = context.read<BudgetBloc>().state;
          if (budgetState is BudgetLoaded) {
            context.read<BudgetBloc>().add(BudgetMonthRequested(budgetState.month));
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.budgetTitle)),
        body: BlocBuilder<BudgetBloc, BudgetState>(
          builder: (context, state) {
            return switch (state) {
              BudgetLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              BudgetError(:final message) => Center(
                child: Text(context.l10n.errorWithMessage(message)),
              ),
              BudgetLoaded() => Column(
                children: [
                  _BudgetHeader(
                    month: state.month,
                    readyToAssign: state.readyToAssign,
                  ),
                  const Divider(height: 1),
                  Expanded(child: _CategoryList(entries: state.entries)),
                ],
              ),
            };
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => CategoryFormSheet.show(context),
          tooltip: context.l10n.newCategory,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _BudgetHeader extends StatelessWidget {
  final YearMonth month;
  final int readyToAssign;

  const _BudgetHeader({required this.month, required this.readyToAssign});

  @override
  Widget build(BuildContext context) {
    final color = readyToAssign < 0
        ? Colors.red
        : readyToAssign == 0
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Colors.green;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Row(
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
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.readyToAssign,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Text(
            AppFormatters.formatHuf(readyToAssign),
            key: const Key('ready-to-assign'),
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final List<CategoryBudgetEntry> entries;

  const _CategoryList({required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.categoriesEmpty,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final grouped = <String?, List<CategoryBudgetEntry>>{};
    for (final entry in entries) {
      grouped.putIfAbsent(entry.category.groupName, () => []).add(entry);
    }

    return ListView(
      children: [
        const _ColumnHeader(),
        for (final group in grouped.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              group.key ?? context.l10n.otherCategories,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          for (final entry in group.value)
            _CategoryRow(key: ValueKey(entry.category.id), entry: entry),
        ],
      ],
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Expanded(flex: 3, child: SizedBox.shrink()),
          Expanded(flex: 2, child: Text(context.l10n.assignedColumn, style: style)),
          Expanded(flex: 2, child: Text(context.l10n.activityColumn, style: style)),
          Expanded(flex: 2, child: Text(context.l10n.availableColumn, style: style)),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatefulWidget {
  final CategoryBudgetEntry entry;

  const _CategoryRow({super.key, required this.entry});

  @override
  State<_CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<_CategoryRow> {
  bool _editingAssigned = false;
  late final TextEditingController _assignedController;

  @override
  void initState() {
    super.initState();
    _assignedController = TextEditingController(
      text: widget.entry.assigned.toString(),
    );
  }

  @override
  void didUpdateWidget(covariant _CategoryRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editingAssigned && oldWidget.entry.assigned != widget.entry.assigned) {
      _assignedController.text = widget.entry.assigned.toString();
    }
  }

  @override
  void dispose() {
    _assignedController.dispose();
    super.dispose();
  }

  void _submitAssigned() {
    final amount = int.tryParse(_assignedController.text.trim());
    setState(() => _editingAssigned = false);
    if (amount == null || amount == widget.entry.assigned) return;
    context.read<BudgetBloc>().add(
      BudgetMoneyAssigned(categoryId: widget.entry.category.id, amount: amount),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bloc = context.read<CategoryBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.deleteCategoryTitle),
        content: Text(
          context.l10n.deleteCategoryConfirm(widget.entry.category.name),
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
      bloc.add(CategoryDeleted(widget.entry.category.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final availableColor = entry.available < 0 ? Colors.red : Colors.green;
    final categoryId = entry.category.id;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: () =>
                  CategoryFormSheet.show(context, existing: entry.category),
              child: Text(entry.category.name, overflow: TextOverflow.ellipsis),
            ),
          ),
          Expanded(
            flex: 2,
            child: _editingAssigned
                ? TextField(
                    key: Key('assigned-input-$categoryId'),
                    controller: _assignedController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    onSubmitted: (_) => _submitAssigned(),
                    onTapOutside: (_) => _submitAssigned(),
                  )
                : GestureDetector(
                    key: Key('assigned-display-$categoryId'),
                    onTap: () => setState(() => _editingAssigned = true),
                    child: Text(AppFormatters.formatHuf(entry.assigned)),
                  ),
          ),
          Expanded(flex: 2, child: Text(AppFormatters.formatHuf(entry.activity))),
          Expanded(
            flex: 2,
            child: Text(
              AppFormatters.formatHuf(entry.available),
              style: TextStyle(color: availableColor, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            tooltip: context.l10n.delete,
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }
}
