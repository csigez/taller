import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/formatting/app_formatters.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/l10n/generated/app_localizations.dart';
import 'package:taller/data/repositories/account_repository_impl.dart';
import 'package:taller/data/repositories/budget_repository_impl.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/data/repositories/transaction_repository_impl.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/budget_month.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/domain/entities/year_month.dart';
import 'package:taller/presentation/dashboard/screens/dashboard_screen.dart';

Future<void> _pumpDashboard(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(
    RepositoryProvider<AppDatabase>.value(
      value: database,
      child: MaterialApp(
        locale: const Locale('hu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const DashboardScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase database;

  setUpAll(() async {
    await initializeDateFormatting('hu_HU');
  });

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  group('DashboardScreen', () {
    testWidgets('shows zero ready-to-assign and no overspending on empty data', (
      tester,
    ) async {
      await _pumpDashboard(tester, database);

      expect(find.text('Beosztható pénz'), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(0)), findsOneWidget);
      expect(
        find.text('Nincs túlköltött kategóriád ebben a hónapban.'),
        findsOneWidget,
      );
    });

    testWidgets('shows income minus assigned as ready-to-assign', (
      tester,
    ) async {
      final month = YearMonth.fromDateTime(DateTime.now());
      await AccountRepositoryImpl(database.accountsDao).save(
        const Account(id: 'acc-1', name: 'Számla', type: AccountType.checking),
      );
      await CategoryRepositoryImpl(database.categoriesDao).save(
        const Category(id: 'cat-1', name: 'Élelmiszer'),
      );
      await TransactionRepositoryImpl(database.transactionsDao).save(
        Transaction(
          id: 'tx-1',
          accountId: 'acc-1',
          amount: 300000,
          date: DateTime(month.year, month.month, 1),
          payee: 'Munkáltató',
        ),
      );
      await BudgetRepositoryImpl(database.budgetMonthsDao).save(
        BudgetMonth(month: month, categoryId: 'cat-1', assignedAmount: 100000),
      );

      await _pumpDashboard(tester, database);

      expect(find.text(AppFormatters.formatHuf(200000)), findsOneWidget);
    });

    testWidgets('lists the most overspent categories', (tester) async {
      final month = YearMonth.fromDateTime(DateTime.now());
      await AccountRepositoryImpl(database.accountsDao).save(
        const Account(id: 'acc-1', name: 'Számla', type: AccountType.checking),
      );
      final categoryRepository = CategoryRepositoryImpl(database.categoriesDao);
      await categoryRepository.save(
        const Category(id: 'cat-1', name: 'Élelmiszer'),
      );
      await categoryRepository.save(
        const Category(id: 'cat-2', name: 'Közlekedés'),
      );
      final transactionRepository = TransactionRepositoryImpl(
        database.transactionsDao,
      );
      await transactionRepository.save(
        Transaction(
          id: 'tx-1',
          accountId: 'acc-1',
          categoryId: 'cat-1',
          amount: -50000,
          date: DateTime(month.year, month.month, 5),
          payee: 'Tesco',
        ),
      );
      await transactionRepository.save(
        Transaction(
          id: 'tx-2',
          accountId: 'acc-1',
          categoryId: 'cat-2',
          amount: -10000,
          date: DateTime(month.year, month.month, 6),
          payee: 'BKK',
        ),
      );

      await _pumpDashboard(tester, database);

      expect(find.text('Élelmiszer'), findsOneWidget);
      expect(find.text('Közlekedés'), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(-50000)), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(-10000)), findsOneWidget);
    });

    testWidgets('quick-add records a transaction and refreshes the overview', (
      tester,
    ) async {
      await AccountRepositoryImpl(database.accountsDao).save(
        const Account(id: 'acc-1', name: 'Számla', type: AccountType.checking),
      );

      await _pumpDashboard(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Új tranzakció'), findsOneWidget);

      await tester.tap(find.text('Bevétel'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transaction-account-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Számla (Folyószámla)').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Összeg (Ft)'),
        '150000',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Rögzítés'));
      await tester.pumpAndSettle();

      // The header now shows the recorded income as ready to assign.
      expect(find.text(AppFormatters.formatHuf(150000)), findsOneWidget);
    });
  });
}
