import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/formatting/app_formatters.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/l10n/generated/app_localizations.dart';
import 'package:taller/data/repositories/account_repository_impl.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/data/repositories/transaction_repository_impl.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/presentation/reports/screens/reports_screen.dart';

Future<void> _pumpReportsScreen(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(
    RepositoryProvider<AppDatabase>.value(
      value: database,
      child: MaterialApp(
        locale: const Locale('hu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const ReportsScreen(),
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

  group('ReportsScreen', () {
    testWidgets('shows empty states when there is no spending', (tester) async {
      await _pumpReportsScreen(tester, database);

      expect(find.text('Nincs kiadás ebben a hónapban.'), findsOneWidget);
      expect(find.text('Nincs kiadás az elmúlt hónapokban.'), findsOneWidget);
    });

    testWidgets('shows a pie chart and legend for the month\'s spending', (
      tester,
    ) async {
      final now = DateTime.now();
      await AccountRepositoryImpl(database.accountsDao).save(
        const Account(id: 'acc-1', name: 'Számla', type: AccountType.checking),
      );
      await CategoryRepositoryImpl(database.categoriesDao).save(
        const Category(id: 'cat-1', name: 'Élelmiszer'),
      );
      final transactionRepository = TransactionRepositoryImpl(
        database.transactionsDao,
      );
      await transactionRepository.save(
        Transaction(
          id: 'tx-1',
          accountId: 'acc-1',
          categoryId: 'cat-1',
          amount: -42000,
          date: DateTime(now.year, now.month, 5),
          payee: 'Tesco',
        ),
      );
      await transactionRepository.save(
        Transaction(
          id: 'tx-2',
          accountId: 'acc-1',
          amount: -8000,
          date: DateTime(now.year, now.month, 6),
          payee: 'Piac',
        ),
      );

      await _pumpReportsScreen(tester, database);

      expect(find.byType(PieChart), findsOneWidget);
      expect(find.byType(LineChart), findsOneWidget);
      expect(find.text('Élelmiszer'), findsOneWidget);
      expect(find.text('Kategorizálatlan'), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(42000)), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(8000)), findsOneWidget);
    });

    testWidgets('month navigation switches to a month without spending', (
      tester,
    ) async {
      final now = DateTime.now();
      await AccountRepositoryImpl(database.accountsDao).save(
        const Account(id: 'acc-1', name: 'Számla', type: AccountType.checking),
      );
      await TransactionRepositoryImpl(database.transactionsDao).save(
        Transaction(
          id: 'tx-1',
          accountId: 'acc-1',
          amount: -8000,
          date: DateTime(now.year, now.month, 6),
          payee: 'Piac',
        ),
      );

      await _pumpReportsScreen(tester, database);
      expect(find.byType(PieChart), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();

      expect(find.text('Nincs kiadás ebben a hónapban.'), findsOneWidget);
      // The trend still includes the previous month's spending.
      expect(find.byType(LineChart), findsOneWidget);
    });
  });
}
