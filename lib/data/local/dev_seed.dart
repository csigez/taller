import 'package:flutter/foundation.dart' show kDebugMode;

import '../../domain/entities/account.dart';
import '../../domain/entities/budget_month.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/year_month.dart';
import '../repositories/account_repository_impl.dart';
import '../repositories/budget_repository_impl.dart';
import '../repositories/category_repository_impl.dart';
import '../repositories/transaction_repository_impl.dart';
import 'app_database.dart';

/// Dev-only helper a helyi adatbázis kézi feltöltéséhez néhány teszt
/// fiókkal/kategóriával/tranzakcióval. Kizárólag manuális teszteléshez és
/// demózáshoz való — SOHA ne hívd production build-ből (ezért is védi
/// [kDebugMode] assert, és a main.dart nem hivatkozik rá).
Future<void> seedDevDatabase(AppDatabase db) async {
  assert(kDebugMode, 'seedDevDatabase csak debug módban futtatható.');

  final accountRepo = AccountRepositoryImpl(db.accountsDao);
  final categoryRepo = CategoryRepositoryImpl(db.categoriesDao);
  final budgetRepo = BudgetRepositoryImpl(db.budgetMonthsDao);
  final transactionRepo = TransactionRepositoryImpl(db.transactionsDao);

  await accountRepo.save(
    const Account(
      id: 'acc-checking',
      name: 'Folyószámla',
      type: AccountType.checking,
    ),
  );
  await accountRepo.save(
    const Account(id: 'acc-cash', name: 'Készpénz', type: AccountType.cash),
  );

  await categoryRepo.save(
    const Category(
      id: 'cat-groceries',
      name: 'Élelmiszer',
      groupName: 'Napi kiadások',
    ),
  );
  await categoryRepo.save(
    const Category(id: 'cat-rent', name: 'Lakbér', groupName: 'Lakhatás'),
  );

  final now = DateTime.now();
  final thisMonth = YearMonth.fromDateTime(now);

  await budgetRepo.save(
    BudgetMonth(
      month: thisMonth,
      categoryId: 'cat-groceries',
      assignedAmount: 50000,
    ),
  );
  await budgetRepo.save(
    BudgetMonth(
      month: thisMonth,
      categoryId: 'cat-rent',
      assignedAmount: 150000,
    ),
  );

  await transactionRepo.save(
    Transaction(
      id: 'tx-salary',
      accountId: 'acc-checking',
      amount: 350000,
      date: DateTime(now.year, now.month, 1),
      payee: 'Munkáltató',
    ),
  );
  await transactionRepo.save(
    Transaction(
      id: 'tx-groceries-1',
      accountId: 'acc-cash',
      categoryId: 'cat-groceries',
      amount: -12000,
      date: DateTime(now.year, now.month, 3),
      payee: 'Lidl',
    ),
  );
  await transactionRepo.save(
    Transaction(
      id: 'tx-rent-1',
      accountId: 'acc-checking',
      categoryId: 'cat-rent',
      amount: -150000,
      date: DateTime(now.year, now.month, 5),
      payee: 'Bérbeadó',
      isCleared: true,
    ),
  );
}
