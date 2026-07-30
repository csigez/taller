import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/onboarding/onboarding_service.dart';
import 'core/router/app_router.dart';
import 'core/security/app_lock_service.dart';
import 'core/security/biometric_authenticator.dart';
import 'core/security/secure_key_value_store.dart';
import 'core/theme/app_theme.dart';
import 'data/local/app_database.dart';
import 'l10n/generated/app_localizations.dart';
import 'presentation/lock/app_lock_gate.dart';
import 'presentation/lock/bloc/lock_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('hu_HU');

  const store = FlutterSecureKeyValueStore();
  const onboardingService = OnboardingService(store);
  final showOnboarding = !await onboardingService.isCompleted();

  runApp(
    TallerApp(
      database: AppDatabase(),
      lockService: const AppLockService(store),
      biometricAuthenticator: LocalAuthBiometricAuthenticator(),
      onboardingService: onboardingService,
      showOnboarding: showOnboarding,
    ),
  );
}

class TallerApp extends StatefulWidget {
  final AppDatabase database;
  final AppLockService lockService;
  final BiometricAuthenticator biometricAuthenticator;
  final OnboardingService onboardingService;
  final bool showOnboarding;

  const TallerApp({
    super.key,
    required this.database,
    required this.lockService,
    required this.biometricAuthenticator,
    required this.onboardingService,
    this.showOnboarding = false,
  });

  @override
  State<TallerApp> createState() => _TallerAppState();
}

class _TallerAppState extends State<TallerApp> {
  // Created once — recreating a GoRouter on rebuild would drop the
  // navigation state.
  late final GoRouter _router = createAppRouter(
    initialLocation: widget.showOnboarding ? '/onboarding' : '/',
  );

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppDatabase>.value(value: widget.database),
        RepositoryProvider<AppLockService>.value(value: widget.lockService),
        RepositoryProvider<BiometricAuthenticator>.value(
          value: widget.biometricAuthenticator,
        ),
        RepositoryProvider<OnboardingService>.value(
          value: widget.onboardingService,
        ),
      ],
      child: BlocProvider(
        create: (_) => LockBloc(
          lockService: widget.lockService,
          biometrics: widget.biometricAuthenticator,
        )..add(const LockStatusRequested()),
        child: MaterialApp.router(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: AppTheme.light,
          routerConfig: _router,
          locale: const Locale('hu'),
          // MVP: csak a magyar aktív; az en .arb struktúra készen áll a
          // későbbi bekapcsolásra (add hozzá itt a Locale('en')-t).
          supportedLocales: const [Locale('hu')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) =>
              AppLockGate(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
