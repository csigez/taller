import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/data/repositories/account_repository_impl.dart';
import 'package:taller/data/repositories/budget_repository_impl.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/data/repositories/transaction_repository_impl.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/budget_month.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/domain/usecases/get_monthly_budget_overview.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('AccountRepositoryImpl round-trip', () {
    test('insert -> read -> update -> delete', () async {
      final repo = AccountRepositoryImpl(db.accountsDao);
      const account = Account(
        id: 'acc-1',
        name: 'Folyószámla',
        type: AccountType.checking,
      );

      await repo.save(account);
      expect(await repo.findById('acc-1'), account);
      expect(await repo.findAll(), [account]);

      const updated = Account(
        id: 'acc-1',
        name: 'Megújult folyószámla',
        type: AccountType.savings,
      );
      await repo.save(updated);
      expect(await repo.findById('acc-1'), updated);

      await repo.delete('acc-1');
      expect(await repo.findById('acc-1'), isNull);
      expect(await repo.findAll(), isEmpty);
    });
  });

  group('CategoryRepositoryImpl round-trip', () {
    test('insert -> read -> update -> delete', () async {
      final repo = CategoryRepositoryImpl(db.categoriesDao);
      const category = Category(
        id: 'cat-1',
        name: 'Élelmiszer',
        groupName: 'Napi kiadások',
      );

      await repo.save(category);
      expect(await repo.findById('cat-1'), category);
      expect(await repo.findAll(), [category]);

      const updated = Category(id: 'cat-1', name: 'Élelmiszer és háztartás');
      await repo.save(updated);
      expect(await repo.findById('cat-1'), updated);

      await repo.delete('cat-1');
      expect(await repo.findById('cat-1'), isNull);
      expect(await repo.findAll(), isEmpty);
    });
  });

  group('BudgetRepositoryImpl round-trip', () {
    test('insert -> read -> update -> delete', () async {
      final categoryRepo = CategoryRepositoryImpl(db.categoriesDao);
      await categoryRepo.save(const Category(id: 'cat-1', name: 'Élelmiszer'));

      final repo = BudgetRepositoryImpl(db.budgetMonthsDao);
      const month = YearMonth(2026, 7);
      const budget = BudgetMonth(
        month: month,
        categoryId: 'cat-1',
        assignedAmount: 10000,
      );

      await repo.save(budget);
      expect(await repo.findByCategoryAndMonth('cat-1', month), budget);
      expect(await repo.findByMonth(month), [budget]);

      const updated = BudgetMonth(
        month: month,
        categoryId: 'cat-1',
        assignedAmount: 20000,
      );
      await repo.save(updated);
      expect(await repo.findByCategoryAndMonth('cat-1', month), updated);
      expect(await repo.sumAssignedUpToMonth(month), 20000);
      expect(await repo.sumAssignedUpToMonth(const YearMonth(2026, 6)), 0);
      expect(await repo.sumAssignedUpToMonth(const YearMonth(2026, 8)), 20000);

      await repo.delete('cat-1', month);
      expect(await repo.findByCategoryAndMonth('cat-1', month), isNull);
    });
  });

  group('TransactionRepositoryImpl round-trip', () {
    test('insert -> read -> update -> delete', () async {
      final accountRepo = AccountRepositoryImpl(db.accountsDao);
      await accountRepo.save(
        const Account(
          id: 'acc-1',
          name: 'Folyószámla',
          type: AccountType.checking,
        ),
      );
      final categoryRepo = CategoryRepositoryImpl(db.categoriesDao);
      await categoryRepo.save(const Category(id: 'cat-1', name: 'Élelmiszer'));

      final repo = TransactionRepositoryImpl(db.transactionsDao);
      final transaction = Transaction(
        id: 'tx-1',
        accountId: 'acc-1',
        categoryId: 'cat-1',
        amount: -5000,
        date: DateTime(2026, 7, 10),
        payee: 'Lidl',
      );

      await repo.save(transaction);
      expect(await repo.findById('tx-1'), transaction);

      final updated = Transaction(
        id: 'tx-1',
        accountId: 'acc-1',
        categoryId: 'cat-1',
        amount: -6000,
        date: DateTime(2026, 7, 10),
        payee: 'Lidl',
        memo: 'heti bevásárlás',
        isCleared: true,
      );
      await repo.save(updated);
      expect(await repo.findById('tx-1'), updated);
      expect(await repo.findAll(), [updated]);
      expect(await repo.findByMonth(const YearMonth(2026, 7)), [updated]);
      expect(await repo.findByCategory('cat-1', const YearMonth(2026, 7)), [
        updated,
      ]);
      expect(await repo.findByMonth(const YearMonth(2026, 6)), isEmpty);

      await repo.delete('tx-1');
      expect(await repo.findById('tx-1'), isNull);
      expect(await repo.findAll(), isEmpty);
    });

    test(
      'sumIncomeUpToMonth csak a pozitív (bevétel) tranzakciókat és csak a megadott hónapig összegzi',
      () async {
        final accountRepo = AccountRepositoryImpl(db.accountsDao);
        await accountRepo.save(
          const Account(
            id: 'acc-1',
            name: 'Folyószámla',
            type: AccountType.checking,
          ),
        );
        final repo = TransactionRepositoryImpl(db.transactionsDao);

        await repo.save(
          Transaction(
            id: 'tx-income-june',
            accountId: 'acc-1',
            amount: 300000,
            date: DateTime(2026, 6, 1),
            payee: 'Munkáltató',
          ),
        );
        await repo.save(
          Transaction(
            id: 'tx-income-july',
            accountId: 'acc-1',
            amount: 320000,
            date: DateTime(2026, 7, 1),
            payee: 'Munkáltató',
          ),
        );
        await repo.save(
          Transaction(
            id: 'tx-income-august',
            accountId: 'acc-1',
            amount: 310000,
            date: DateTime(2026, 8, 1),
            payee: 'Munkáltató',
          ),
        );
        await repo.save(
          Transaction(
            id: 'tx-expense-july',
            accountId: 'acc-1',
            amount: -12000,
            date: DateTime(2026, 7, 5),
            payee: 'Lidl',
          ),
        );

        expect(await repo.sumIncomeUpToMonth(const YearMonth(2026, 7)), 620000);
      },
    );
  });

  group('havi összesítés kategóriánként (bonyolultabb lekérdezés)', () {
    test(
      'sumActivityByCategoryForMonth kategóriánként csoportosítva összegzi a havi tranzakciókat',
      () async {
        final accountRepo = AccountRepositoryImpl(db.accountsDao);
        await accountRepo.save(
          const Account(
            id: 'acc-1',
            name: 'Folyószámla',
            type: AccountType.checking,
          ),
        );
        final categoryRepo = CategoryRepositoryImpl(db.categoriesDao);
        await categoryRepo.save(
          const Category(id: 'cat-groceries', name: 'Élelmiszer'),
        );
        await categoryRepo.save(const Category(id: 'cat-rent', name: 'Lakbér'));

        final txRepo = TransactionRepositoryImpl(db.transactionsDao);
        await txRepo.save(
          Transaction(
            id: 'tx-1',
            accountId: 'acc-1',
            categoryId: 'cat-groceries',
            amount: -3000,
            date: DateTime(2026, 7, 2),
            payee: 'Lidl',
          ),
        );
        await txRepo.save(
          Transaction(
            id: 'tx-2',
            accountId: 'acc-1',
            categoryId: 'cat-groceries',
            amount: -2000,
            date: DateTime(2026, 7, 15),
            payee: 'Spar',
          ),
        );
        await txRepo.save(
          Transaction(
            id: 'tx-3',
            accountId: 'acc-1',
            categoryId: 'cat-rent',
            amount: -100000,
            date: DateTime(2026, 7, 5),
            payee: 'Bérbeadó',
          ),
        );
        // Előző hónapi tétel — nem szabad, hogy beleszámítson.
        await txRepo.save(
          Transaction(
            id: 'tx-4',
            accountId: 'acc-1',
            categoryId: 'cat-groceries',
            amount: -9999,
            date: DateTime(2026, 6, 30),
            payee: 'Lidl',
          ),
        );
        // Kategorizálatlan tétel — nem szabad, hogy szerepeljen az összesítésben.
        await txRepo.save(
          Transaction(
            id: 'tx-5',
            accountId: 'acc-1',
            amount: -500,
            date: DateTime(2026, 7, 20),
            payee: 'Ismeretlen',
          ),
        );

        final summary = await db.transactionsDao.sumActivityByCategoryForMonth(
          const YearMonth(2026, 7),
        );

        expect(summary, {'cat-groceries': -5000, 'cat-rent': -100000});
      },
    );
  });

  group('use case integráció valós Drift adatbázison', () {
    test(
      'GetMonthlyBudgetOverview valós repository implementációkon keresztül',
      () async {
        final accountRepo = AccountRepositoryImpl(db.accountsDao);
        final categoryRepo = CategoryRepositoryImpl(db.categoriesDao);
        final budgetRepo = BudgetRepositoryImpl(db.budgetMonthsDao);
        final transactionRepo = TransactionRepositoryImpl(db.transactionsDao);

        await accountRepo.save(
          const Account(
            id: 'acc-1',
            name: 'Folyószámla',
            type: AccountType.checking,
          ),
        );
        await categoryRepo.save(
          const Category(id: 'cat-1', name: 'Élelmiszer'),
        );
        await budgetRepo.save(
          const BudgetMonth(
            month: YearMonth(2026, 7),
            categoryId: 'cat-1',
            assignedAmount: 50000,
          ),
        );
        await transactionRepo.save(
          Transaction(
            id: 'tx-1',
            accountId: 'acc-1',
            categoryId: 'cat-1',
            amount: -12000,
            date: DateTime(2026, 7, 3),
            payee: 'Lidl',
          ),
        );

        final useCase = GetMonthlyBudgetOverview(
          categoryRepository: categoryRepo,
          budgetRepository: budgetRepo,
          transactionRepository: transactionRepo,
        );

        final result = await useCase(const YearMonth(2026, 7));

        expect(result, hasLength(1));
        expect(result.first.category.id, 'cat-1');
        expect(result.first.assigned, 50000);
        expect(result.first.activity, -12000);
        expect(result.first.available, 38000);
      },
    );
  });
}
