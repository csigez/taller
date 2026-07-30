import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/onboarding/onboarding_service.dart';
import 'package:taller/core/security/app_lock_service.dart';
import 'package:taller/data/local/app_database.dart';

import 'package:taller/main.dart';

import 'helpers/fake_security.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('hu_HU');
  });

  late AppDatabase database;
  late AppLockService lockService;
  late FakeBiometricAuthenticator biometrics;
  late OnboardingService onboardingService;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    lockService = AppLockService(InMemorySecureKeyValueStore());
    biometrics = FakeBiometricAuthenticator();
    onboardingService = OnboardingService(InMemorySecureKeyValueStore());
  });

  tearDown(() => database.close());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      TallerApp(
        database: database,
        lockService: lockService,
        biometricAuthenticator: biometrics,
        onboardingService: onboardingService,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('TallerApp starts on the dashboard with bottom navigation', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Kezdőlap'), findsWidgets);
    expect(find.text('Beosztható pénz'), findsOneWidget);
    // All bottom navigation destinations are present.
    expect(find.text('Fiókok'), findsOneWidget);
    expect(find.text('Büdzsé'), findsOneWidget);
    expect(find.text('Tranzakciók'), findsOneWidget);
    expect(find.text('Riportok'), findsOneWidget);
  });

  testWidgets('a locked app only opens after the correct PIN', (tester) async {
    await lockService.enableWithPin('1234');

    await pumpApp(tester);

    // Locked: the dashboard is not reachable yet.
    expect(find.text('Az alkalmazás zárolva van'), findsOneWidget);
    expect(find.text('Beosztható pénz'), findsNothing);

    // Wrong PIN → error, still locked.
    await tester.enterText(find.byKey(const Key('lock-pin-input')), '9999');
    await tester.tap(find.text('Feloldás'));
    await tester.pumpAndSettle();
    expect(find.text('Hibás PIN-kód'), findsOneWidget);
    expect(find.text('Beosztható pénz'), findsNothing);

    // Correct PIN → the app opens.
    await tester.enterText(find.byKey(const Key('lock-pin-input')), '1234');
    await tester.tap(find.text('Feloldás'));
    await tester.pumpAndSettle();
    expect(find.text('Beosztható pénz'), findsOneWidget);
  });

  testWidgets('the app is not locked when the lock is disabled', (tester) async {
    await pumpApp(tester);

    expect(find.text('Az alkalmazás zárolva van'), findsNothing);
    expect(find.text('Beosztható pénz'), findsOneWidget);
  });
}
