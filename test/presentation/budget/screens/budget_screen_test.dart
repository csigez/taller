import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/formatting/app_formatters.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/l10n/generated/app_localizations.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/data/repositories/transaction_repository_impl.dart';
import 'package:taller/domain/entities/category.dart';
import 'package:taller/domain/entities/transaction.dart';
import 'package:taller/presentation/budget/screens/budget_screen.dart';

Future<void> _pumpBudgetScreen(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(
    RepositoryProvider<AppDatabase>.value(
      value: database,
      child: MaterialApp(
        locale: const Locale('hu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const BudgetScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

String _textOf(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data ?? '';

Future<void> _assign(WidgetTester tester, String categoryId, String amount) async {
  await tester.tap(find.byKey(Key('assigned-display-$categoryId')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(Key('assigned-input-$categoryId')), amount);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  group('BudgetScreen', () {
    testWidgets('shows the empty state when there are no categories', (
      tester,
    ) async {
      await _pumpBudgetScreen(tester, database);

      expect(find.text('Még nincs kategóriád, adj hozzá egyet'), findsOneWidget);
    });

    testWidgets(
      'assigning money to a category updates its assigned column and decreases ready to assign',
      (tester) async {
        final categoryRepo = CategoryRepositoryImpl(database.categoriesDao);
        final transactionRepo = TransactionRepositoryImpl(
          database.transactionsDao,
        );
        await categoryRepo.save(
          const Category(id: 'cat-groceries', name: 'Élelmiszer'),
        );
        await transactionRepo.save(
          Transaction(
            id: 'tx-salary',
            accountId: 'acc1',
            amount: 300000,
            date: DateTime.now(),
            payee: 'Munkáltató',
          ),
        );

        await _pumpBudgetScreen(tester, database);

        expect(
          _textOf(tester, const Key('ready-to-assign')),
          AppFormatters.formatHuf(300000),
        );

        await _assign(tester, 'cat-groceries', '50000');

        expect(
          _textOf(tester, const Key('ready-to-assign')),
          AppFormatters.formatHuf(250000),
        );

        final assignedText = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const Key('assigned-display-cat-groceries')),
            matching: find.byType(Text),
          ),
        );
        expect(assignedText.data, AppFormatters.formatHuf(50000));
      },
    );

    testWidgets(
      'an assignment made in one month is still there after navigating away and back',
      (tester) async {
        final categoryRepo = CategoryRepositoryImpl(database.categoriesDao);
        await categoryRepo.save(
          const Category(id: 'cat-groceries', name: 'Élelmiszer'),
        );

        await _pumpBudgetScreen(tester, database);
        await _assign(tester, 'cat-groceries', '40000');

        await tester.tap(find.byIcon(Icons.chevron_right));
        await tester.pumpAndSettle();
        // Ready to assign is cumulative (income minus assignments up to and
        // including the shown month), so the 40 000 assigned last month
        // still counts against it here even with nothing assigned this month.
        expect(
          _textOf(tester, const Key('ready-to-assign')),
          AppFormatters.formatHuf(-40000),
        );

        await tester.tap(find.byIcon(Icons.chevron_left));
        await tester.pumpAndSettle();

        final assignedText = tester.widget<Text>(
          find.descendant(
            of: find.byKey(const Key('assigned-display-cat-groceries')),
            matching: find.byType(Text),
          ),
        );
        expect(assignedText.data, AppFormatters.formatHuf(40000));
      },
    );

    testWidgets('creating a category adds it to the list under its group', (
      tester,
    ) async {
      await _pumpBudgetScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Név'), 'Szórakozás');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Csoport (opcionális)'),
        'Szabadidő',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pumpAndSettle();

      expect(find.text('Szabadidő'), findsOneWidget);
      expect(find.text('Szórakozás'), findsOneWidget);
      expect(find.text('Még nincs kategóriád, adj hozzá egyet'), findsNothing);
    });

    testWidgets('editing a category updates its name in the list', (tester) async {
      final categoryRepo = CategoryRepositoryImpl(database.categoriesDao);
      await categoryRepo.save(const Category(id: 'cat-fun', name: 'Szórakozás'));

      await _pumpBudgetScreen(tester, database);

      await tester.tap(find.text('Szórakozás'));
      await tester.pumpAndSettle();

      expect(find.text('Kategória szerkesztése'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Név'), 'Kultúra');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Mentés'));
      await tester.pumpAndSettle();

      expect(find.text('Kultúra'), findsOneWidget);
      expect(find.text('Szórakozás'), findsNothing);
    });

    testWidgets('deleting a category asks for confirmation before removing it', (
      tester,
    ) async {
      final categoryRepo = CategoryRepositoryImpl(database.categoriesDao);
      await categoryRepo.save(const Category(id: 'cat-fun', name: 'Szórakozás'));

      await _pumpBudgetScreen(tester, database);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Kategória törlése'), findsOneWidget);

      await tester.tap(find.text('Mégse'));
      await tester.pumpAndSettle();
      expect(find.text('Szórakozás'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Törlés'));
      await tester.pumpAndSettle();

      expect(find.text('Szórakozás'), findsNothing);
      expect(find.text('Még nincs kategóriád, adj hozzá egyet'), findsOneWidget);
    });
  });
}
