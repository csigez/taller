import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/sequential_event_transformer.dart';
import '../../../domain/entities/category_budget_entry.dart';
import '../../../domain/entities/year_month.dart';
import '../../../domain/usecases/assign_money_to_category.dart';
import '../../../domain/usecases/calculate_ready_to_assign.dart';
import '../../../domain/usecases/get_monthly_budget_overview.dart';

part 'budget_event.dart';
part 'budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final GetMonthlyBudgetOverview getMonthlyBudgetOverview;
  final CalculateReadyToAssign calculateReadyToAssign;
  final AssignMoneyToCategory assignMoneyToCategory;

  YearMonth _currentMonth;

  BudgetBloc({
    required this.getMonthlyBudgetOverview,
    required this.calculateReadyToAssign,
    required this.assignMoneyToCategory,
    required YearMonth initialMonth,
  }) : _currentMonth = initialMonth,
       super(const BudgetLoading()) {
    // A single registration (rather than one per event subtype) plus
    // `sequential()` guarantees every event is handled one at a time, in
    // arrival order — required since handlers read-then-write the shared
    // `_currentMonth` field before awaiting a use case call.
    on<BudgetEvent>(_onEvent, transformer: sequential());
  }

  Future<void> _onEvent(BudgetEvent event, Emitter<BudgetState> emit) async {
    switch (event) {
      case BudgetMonthRequested(:final month):
        _currentMonth = month;
        await _load(emit);
      case BudgetNextMonthRequested():
        _currentMonth = _currentMonth.next;
        await _load(emit);
      case BudgetPreviousMonthRequested():
        _currentMonth = _currentMonth.previous;
        await _load(emit);
      case BudgetMoneyAssigned(:final categoryId, :final amount):
        try {
          await assignMoneyToCategory(
            categoryId: categoryId,
            month: _currentMonth,
            amount: amount,
          );
        } catch (e) {
          emit(BudgetError(e.toString()));
          return;
        }
        await _load(emit);
    }
  }

  Future<void> _load(Emitter<BudgetState> emit) async {
    emit(const BudgetLoading());
    try {
      final entries = await getMonthlyBudgetOverview(_currentMonth);
      final readyToAssign = await calculateReadyToAssign(_currentMonth);
      emit(
        BudgetLoaded(
          month: _currentMonth,
          entries: entries,
          readyToAssign: readyToAssign,
        ),
      );
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }
}
