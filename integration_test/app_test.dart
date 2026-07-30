import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/formatting/app_formatters.dart';
import 'package:taller/core/onboarding/onboarding_service.dart';
import 'package:taller/core/security/app_lock_service.dart';
import 'package:taller/core/security/biometric_authenticator.dart';
import 'package:taller/core/security/secure_key_value_store.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/main.dart';

/// In-memory doubles so the end-to-end flow does not depend on the device's
/// keychain/biometrics state (integration tests must be repeatable).
class _InMemoryStore implements SecureKeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _NoBiometrics implements BiometricAuthenticator {
  @override
  Future<bool> get isAvailable async => false;

  @override
  Future<bool> authenticate(String localizedReason) async => false;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'happy path: account -> category -> assign -> transaction -> overview',
    (tester) async {
      await initializeDateFormatting('hu_HU');
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await tester.pumpWidget(
        TallerApp(
          database: database,
          lockService: AppLockService(_InMemoryStore()),
          biometricAuthenticator: _NoBiometrics(),
          onboardingService: OnboardingService(_InMemoryStore()),
        ),
      );
      await tester.pumpAndSettle();

      // 1) Create an account with an opening balance on the Accounts tab.
      await tester.tap(find.text('Fiókok'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Név'),
        'Folyószámla',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kezdő egyenleg (Ft)'),
        '250000',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pumpAndSettle();
      expect(find.text(AppFormatters.formatHuf(250000)), findsOneWidget);

      // 2) Create a category on the Budget tab.
      await tester.tap(find.text('Büdzsé'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Név'),
        'Élelmiszer',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Létrehozás'));
      await tester.pumpAndSettle();
      expect(find.text('Élelmiszer'), findsOneWidget);

      // The opening balance shows up as ready to assign.
      expect(
        tester.widget<Text>(find.byKey(const Key('ready-to-assign'))).data,
        AppFormatters.formatHuf(250000),
      );

      // 3) Assign money to the category.
      final assignedDisplay = find.byWidgetPredicate(
        (w) => w.key != null && w.key.toString().contains('assigned-display-'),
      );
      await tester.tap(assignedDisplay);
      await tester.pumpAndSettle();
      final assignedInput = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.key != null &&
            w.key.toString().contains('assigned-input-'),
      );
      await tester.enterText(assignedInput, '60000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('ready-to-assign'))).data,
        AppFormatters.formatHuf(190000),
      );

      // 4) Record an expense on the Transactions tab.
      await tester.tap(find.text('Tranzakciók'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transaction-account-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Folyószámla (Folyószámla)').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transaction-category-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Élelmiszer').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Összeg (Ft)'),
        '15000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kedvezményezett'),
        'Tesco',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Rögzítés'));
      await tester.pumpAndSettle();
      expect(find.text('Tesco'), findsOneWidget);

      // 5) The account balance reflects the expense.
      await tester.tap(find.text('Fiókok'));
      await tester.pumpAndSettle();
      expect(find.text(AppFormatters.formatHuf(235000)), findsOneWidget);

      // 6) The budget shows the category activity and available amounts.
      await tester.tap(find.text('Büdzsé'));
      await tester.pumpAndSettle();
      expect(find.text(AppFormatters.formatHuf(-15000)), findsOneWidget);
      expect(find.text(AppFormatters.formatHuf(45000)), findsOneWidget);

      // 7) The dashboard still shows the correct ready-to-assign amount.
      await tester.tap(find.text('Kezdőlap'));
      await tester.pumpAndSettle();
      expect(find.text(AppFormatters.formatHuf(190000)), findsOneWidget);
    },
  );
}
