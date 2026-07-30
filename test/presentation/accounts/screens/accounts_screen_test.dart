import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/formatting/app_formatters.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/l10n/generated/app_localizations.dart';
import 'package:taller/presentation/accounts/screens/accounts_screen.dart';

Future<void> _pumpAccountsScreen(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(
    RepositoryProvider<AppDatabase>.value(
      value: database,
      child: MaterialApp(
        locale: const Locale('hu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const AccountsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  group('AccountsScreen', () {
    testWidgets('shows the empty state when there are no accounts', (
      tester,
    ) async {
      await _pumpAccountsScreen(tester, database);

      expect(find.text('Még nincs fiókod, adj hozzá egyet'), findsOneWidget);
    });

    testWidgets('creating an account adds it to the list with its opening balance', (
      tester,
    ) async {
      await _pumpAccountsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Név'), 'Fizetési számla');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kezdő egyenleg (Ft)'),
        '150000',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pumpAndSettle();

      expect(find.text('Fizetési számla'), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(150000)), findsOneWidget);
      expect(find.text('Még nincs fiókod, adj hozzá egyet'), findsNothing);
    });

    testWidgets('shows a validation error when the name is left empty', (
      tester,
    ) async {
      await _pumpAccountsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pump();

      expect(find.text('A név megadása kötelező'), findsOneWidget);
    });

    testWidgets('editing an account updates its name in the list', (tester) async {
      await _pumpAccountsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Név'), 'Készpénz');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Készpénz'));
      await tester.pumpAndSettle();

      expect(find.text('Fiók szerkesztése'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextFormField, 'Név'), 'Zsebpénz');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Mentés'));
      await tester.pumpAndSettle();

      expect(find.text('Zsebpénz'), findsOneWidget);
      expect(find.text('Készpénz'), findsNothing);
    });

    testWidgets('deleting an account asks for confirmation before removing it', (
      tester,
    ) async {
      await _pumpAccountsScreen(tester, database);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Név'), 'Készpénz');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Fiók törlése'), findsOneWidget);

      // Cancel first — the account must still be there.
      await tester.tap(find.text('Mégse'));
      await tester.pumpAndSettle();
      expect(find.text('Készpénz'), findsOneWidget);

      // Now actually delete it.
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Törlés'));
      await tester.pumpAndSettle();

      expect(find.text('Készpénz'), findsNothing);
      expect(find.text('Még nincs fiókod, adj hozzá egyet'), findsOneWidget);
    });
  });
}
