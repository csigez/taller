import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/category_budget_entry.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/usecases/assign_money_to_category.dart';
import 'package:taller/domain/usecases/calculate_ready_to_assign.dart';
import 'package:taller/domain/usecases/get_monthly_budget_overview.dart';
import 'package:taller/presentation/budget/bloc/budget_bloc.dart';

import '../../../helpers/fake_repositories.dart';

void main() {
  late FakeCategoryRepository categoryRepo;
  late FakeBudgetRepository budgetRepo;
  late FakeTransactionRepository transactionRepo;
  late GetMonthlyBudgetOverview getOverview;
  late CalculateReadyToAssign calculateReady;
  late AssignMoneyToCategory assignMoney;

  const jan = YearMonth(2026, 1);
  const feb = YearMonth(2026, 2);
  const groceries = Category(id: 'cat-groceries', name: 'Élelmiszer');

  BudgetBloc buildBloc({YearMonth initialMonth = jan}) => BudgetBloc(
    getMonthlyBudgetOverview: getOverview,
    calculateReadyToAssign: calculateReady,
    assignMoneyToCategory: assignMoney,
    initialMonth: initialMonth,
  );

  setUp(() {
    categoryRepo = FakeCategoryRepository();
    budgetRepo = FakeBudgetRepository();
    transactionRepo = FakeTransactionRepository();
    getOverview = GetMonthlyBudgetOverview(
      categoryRepository: categoryRepo,
      budgetRepository: budgetRepo,
      transactionRepository: transactionRepo,
    );
    calculateReady = CalculateReadyToAssign(
      transactionRepository: transactionRepo,
      budgetRepository: budgetRepo,
    );
    assignMoney = AssignMoneyToCategory(budgetRepo);
  });

  group('BudgetBloc', () {
    blocTest<BudgetBloc, BudgetState>(
      'BudgetMonthRequested loads the overview and ready-to-assign for that month',
      build: buildBloc,
      setUp: () async {
        await categoryRepo.save(groceries);
        await transactionRepo.save(
          Transaction(
            id: 'tx-salary',
            accountId: 'acc1',
            amount: 300000,
            date: DateTime(2026, 1, 1),
            payee: 'Munkáltató',
          ),
        );
        await assignMoney(categoryId: groceries.id, month: jan, amount: 50000);
      },
      act: (bloc) => bloc.add(const BudgetMonthRequested(jan)),
      expect: () => [
        const BudgetLoading(),
        BudgetLoaded(
          month: jan,
          entries: const [
            CategoryBudgetEntry(category: groceries, assigned: 50000, activity: 0),
          ],
          readyToAssign: 250000,
        ),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'BudgetNextMonthRequested advances the month from the initial one',
      build: () => buildBloc(initialMonth: jan),
      act: (bloc) => bloc.add(const BudgetNextMonthRequested()),
      expect: () => [
        const BudgetLoading(),
        const BudgetLoaded(month: feb, entries: [], readyToAssign: 0),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'BudgetPreviousMonthRequested goes back a month from the currently loaded one',
      build: () => buildBloc(initialMonth: feb),
      act: (bloc) => bloc.add(const BudgetPreviousMonthRequested()),
      expect: () => [
        const BudgetLoading(),
        const BudgetLoaded(month: jan, entries: [], readyToAssign: 0),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'BudgetMoneyAssigned assigns to the currently displayed month and reloads',
      build: buildBloc,
      setUp: () async => categoryRepo.save(groceries),
      act: (bloc) => bloc
        ..add(const BudgetMonthRequested(jan))
        ..add(const BudgetMoneyAssigned(categoryId: 'cat-groceries', amount: 40000)),
      expect: () => [
        const BudgetLoading(),
        BudgetLoaded(
          month: jan,
          entries: const [
            CategoryBudgetEntry(category: groceries, assigned: 0, activity: 0),
          ],
          readyToAssign: 0,
        ),
        const BudgetLoading(),
        BudgetLoaded(
          month: jan,
          entries: const [
            CategoryBudgetEntry(category: groceries, assigned: 40000, activity: 0),
          ],
          readyToAssign: -40000,
        ),
      ],
      verify: (_) async {
        final saved = await budgetRepo.findByCategoryAndMonth('cat-groceries', jan);
        expect(saved?.assignedAmount, 40000);
      },
    );

    blocTest<BudgetBloc, BudgetState>(
      'emits an error state when the overview use case fails',
      build: () {
        categoryRepo.errorToThrow = Exception('db unavailable');
        return buildBloc();
      },
      act: (bloc) => bloc.add(const BudgetMonthRequested(jan)),
      expect: () => [
        const BudgetLoading(),
        const BudgetError('Exception: db unavailable'),
      ],
    );

    blocTest<BudgetBloc, BudgetState>(
      'emits an error state when assigning money fails',
      build: () {
        budgetRepo.errorToThrow = Exception('write failed');
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const BudgetMoneyAssigned(categoryId: 'cat-groceries', amount: 10000),
      ),
      expect: () => [const BudgetError('Exception: write failed')],
    );
  });
}
