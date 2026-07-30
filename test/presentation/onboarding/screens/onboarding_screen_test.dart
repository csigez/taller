import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/onboarding/onboarding_service.dart';
import 'package:taller/core/security/app_lock_service.dart';
import 'package:taller/data/local/app_database.dart';
import 'package:taller/data/repositories/account_repository_impl.dart';
import 'package:taller/data/repositories/category_repository_impl.dart';
import 'package:taller/main.dart';

import '../../../helpers/fake_security.dart';

void main() {
  late AppDatabase database;
  late OnboardingService onboardingService;

  setUpAll(() async {
    await initializeDateFormatting('hu_HU');
  });

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    onboardingService = OnboardingService(InMemorySecureKeyValueStore());
  });

  tearDown(() => database.close());

  Future<void> pumpAppWithOnboarding(WidgetTester tester) async {
    await tester.pumpWidget(
      TallerApp(
        database: database,
        lockService: AppLockService(InMemorySecureKeyValueStore()),
        biometricAuthenticator: FakeBiometricAuthenticator(),
        onboardingService: onboardingService,
        showOnboarding: true,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pumpAndSettle();
  }

  group('Onboarding', () {
    testWidgets('walks through the intro and wizard, then lands on the dashboard', (
      tester,
    ) async {
      await pumpAppWithOnboarding(tester);

      // Intro pages.
      expect(
        find.text('Üdvözöl a borítékos költségvetés!'),
        findsOneWidget,
      );
      await tapNext(tester);
      expect(find.text('Büdzsé és kategóriák'), findsOneWidget);
      await tapNext(tester);
      expect(find.text('Fiókok és tranzakciók'), findsOneWidget);
      await tapNext(tester);

      // Account step.
      expect(find.text('Hozd létre az első fiókod'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('onboarding-account-name')),
        'Folyószámla',
      );
      await tester.enterText(
        find.byKey(const Key('onboarding-opening-balance')),
        '250000',
      );
      await tapNext(tester);

      // Categories step: templates are pre-selected; deselect one.
      expect(find.text('Válassz kezdő kategóriákat'), findsOneWidget);
      await tester.tap(find.text('Szórakozás'));
      await tester.pumpAndSettle();
      await tapNext(tester);

      // Landed on the dashboard with the opening balance ready to assign.
      expect(find.text('Beosztható pénz'), findsOneWidget);

      // Data really got created.
      final accounts =
          await AccountRepositoryImpl(database.accountsDao).findAll();
      expect(accounts.single.name, 'Folyószámla');
      final categories =
          await CategoryRepositoryImpl(database.categoriesDao).findAll();
      expect(categories.map((c) => c.name), isNot(contains('Szórakozás')));
      expect(categories.map((c) => c.name), contains('Lakhatás'));
      expect(await onboardingService.isCompleted(), isTrue);
    });

    testWidgets('does not move past the account step without a name', (
      tester,
    ) async {
      await pumpAppWithOnboarding(tester);

      await tapNext(tester);
      await tapNext(tester);
      await tapNext(tester);
      expect(find.text('Hozd létre az első fiókod'), findsOneWidget);

      // Try to continue with an empty name.
      await tapNext(tester);

      expect(find.text('A név megadása kötelező'), findsOneWidget);
      expect(find.text('Válassz kezdő kategóriákat'), findsNothing);
    });
  });
}
