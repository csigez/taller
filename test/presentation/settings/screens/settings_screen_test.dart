import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/security/app_lock_service.dart';
import 'package:taller/l10n/generated/app_localizations.dart';
import 'package:taller/presentation/settings/screens/settings_screen.dart';

import '../../../helpers/fake_security.dart';

Future<void> _pumpSettings(WidgetTester tester, AppLockService service) async {
  await tester.pumpWidget(
    RepositoryProvider<AppLockService>.value(
      value: service,
      child: MaterialApp(
        locale: const Locale('hu'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppLockService lockService;

  setUp(() {
    lockService = AppLockService(InMemorySecureKeyValueStore());
  });

  group('SettingsScreen', () {
    testWidgets('enabling the lock asks for a PIN and stores it', (
      tester,
    ) async {
      await _pumpSettings(tester, lockService);

      await tester.tap(find.byKey(const Key('app-lock-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('PIN-kód beállítása'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('new-pin-input')), '1234');
      await tester.enterText(
        find.byKey(const Key('confirm-pin-input')),
        '1234',
      );
      await tester.tap(find.text('Mentés'));
      await tester.pumpAndSettle();

      expect(await lockService.isEnabled(), isTrue);
      expect(await lockService.verifyPin('1234'), isTrue);
      expect(find.text('PIN-kód elmentve'), findsOneWidget);
      expect(find.text('PIN-kód módosítása'), findsOneWidget);
    });

    testWidgets('rejects mismatching PIN confirmation', (tester) async {
      await _pumpSettings(tester, lockService);

      await tester.tap(find.byKey(const Key('app-lock-toggle')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('new-pin-input')), '1234');
      await tester.enterText(
        find.byKey(const Key('confirm-pin-input')),
        '5678',
      );
      await tester.tap(find.text('Mentés'));
      await tester.pumpAndSettle();

      expect(find.text('A két PIN-kód nem egyezik'), findsOneWidget);
      expect(await lockService.isEnabled(), isFalse);
    });

    testWidgets('disabling the lock turns it off', (tester) async {
      await lockService.enableWithPin('1234');
      await _pumpSettings(tester, lockService);

      await tester.tap(find.byKey(const Key('app-lock-toggle')));
      await tester.pumpAndSettle();

      expect(await lockService.isEnabled(), isFalse);
      expect(find.text('PIN-kód módosítása'), findsNothing);
    });
  });
}
