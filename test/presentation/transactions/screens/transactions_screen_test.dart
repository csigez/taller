import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/formatting/app_formatters.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/l10n/generated/app_localizations.dart';
import 'package:taller/data/repositories/account_repository_impl.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/domain/entities/account.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/presentation/transactions/screens/transactions_screen.dart';

Future<void> _pumpTransactionsScreen(
  WidgetTester tester,
  AppDatabase database,
) async {
  await tester.pumpWidget(
    RepositoryProvider<AppDatabase>.value(
      value: database,
      child: MaterialApp(
        locale: const Locale('hu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const TransactionsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _seedAccountAndCategory(AppDatabase database) async {
  await AccountRepositoryImpl(database.accountsDao).save(
    const Account(id: 'acc-1', name: 'Folyószámla', type: AccountType.checking),
  );
  await CategoryRepositoryImpl(database.categoriesDao).save(
    const Category(id: 'cat-1', name: 'Élelmiszer'),
  );
}

Future<void> _createTransaction(
  WidgetTester tester, {
  required String amount,
  String? payee,
}) async {
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(const Key('transaction-account-picker')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Folyószámla (Folyószámla)').last);
  await tester.pumpAndSettle();

  await tester.enterText(
    find.widgetWithText(TextFormField, 'Összeg (Ft)'),
    amount,
  );
  if (payee != null) {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kedvezményezett'),
      payee,
    );
  }
  await tester.tap(find.widgetWithText(ElevatedButton, 'Rögzítés'));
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

  group('TransactionsScreen', () {
    testWidgets('shows the empty state when there are no transactions', (
      tester,
    ) async {
      await _pumpTransactionsScreen(tester, database);

      expect(find.text('Még nincs tranzakciód, rögzíts egyet'), findsOneWidget);
    });

    testWidgets('recording an expense adds it to the list with a negative amount', (
      tester,
    ) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);

      await _createTransaction(tester, amount: '5000', payee: 'Tesco');

      expect(find.text('Tesco'), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(-5000)), findsOneWidget);
    });

    testWidgets('recording an income stores a positive amount', (tester) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bevétel'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('transaction-account-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Folyószámla (Folyószámla)').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Összeg (Ft)'),
        '250000',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Rögzítés'));
      await tester.pumpAndSettle();

      expect(find.text(AppFormatters.formatHuf(250000)), findsOneWidget);
    });

    testWidgets('shows validation errors when account and amount are missing', (
      tester,
    ) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Rögzítés'));
      await tester.pump();

      expect(find.text('A fiók kiválasztása kötelező'), findsOneWidget);
      expect(find.text('Az összeg megadása kötelező'), findsOneWidget);
    });

    testWidgets('rejects a non-positive amount', (tester) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Összeg (Ft)'),
        '0',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Rögzítés'));
      await tester.pump();

      expect(find.text('Adj meg egy pozitív egész összeget'), findsOneWidget);
    });

    testWidgets('warns instead of opening the form when there is no account', (
      tester,
    ) async {
      await _pumpTransactionsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Új tranzakció'), findsNothing);
      expect(
        find.text('Előbb hozz létre egy fiókot a Fiókok képernyőn'),
        findsOneWidget,
      );
    });

    testWidgets('editing a transaction updates the list', (tester) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);
      await _createTransaction(tester, amount: '5000', payee: 'Tesco');

      await tester.tap(find.text('Tesco'));
      await tester.pumpAndSettle();

      expect(find.text('Tranzakció szerkesztése'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kedvezményezett'),
        'Aldi',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Mentés'));
      await tester.pumpAndSettle();

      expect(find.text('Aldi'), findsOneWidget);
      expect(find.text('Tesco'), findsNothing);
    });

    testWidgets('swipe-to-delete asks for confirmation before removing', (
      tester,
    ) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);
      await _createTransaction(tester, amount: '5000', payee: 'Tesco');

      await tester.drag(find.text('Tesco'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Tranzakció törlése'), findsOneWidget);

      // Cancel first — the transaction must still be there.
      await tester.tap(find.text('Mégse'));
      await tester.pumpAndSettle();
      expect(find.text('Tesco'), findsOneWidget);

      // Now actually delete it.
      await tester.drag(find.text('Tesco'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Törlés'));
      await tester.pumpAndSettle();

      expect(find.text('Tesco'), findsNothing);
      expect(find.text('Még nincs tranzakciód, rögzíts egyet'), findsOneWidget);
    });

    testWidgets('search filters the list by payee', (tester) async {
      await _seedAccountAndCategory(database);
      await _pumpTransactionsScreen(tester, database);
      await _createTransaction(tester, amount: '5000', payee: 'Tesco');
      await _createTransaction(tester, amount: '3000', payee: 'Aldi');

      await tester.enterText(
        find.byKey(const Key('transaction-search')),
        'tesco',
      );
      await tester.pumpAndSettle();

      expect(find.text('Tesco'), findsOneWidget);
      expect(find.text('Aldi'), findsNothing);
    });
  });
}
