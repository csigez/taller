import 'package:go_router/go_router.dart';

import '../../presentation/accounts/screens/accounts_screen.dart';
import '../../presentation/budget/screens/budget_screen.dart';
import '../../presentation/dashboard/screens/dashboard_screen.dart';
import '../../presentation/onboarding/screens/onboarding_screen.dart';
import '../../presentation/reports/screens/reports_screen.dart';
import '../../presentation/settings/screens/settings_screen.dart';
import '../../presentation/shell/app_shell.dart';
import '../../presentation/transactions/screens/transactions_screen.dart';

/// Alkalmazás-szintű navigációs gráf: a fő képernyők egy közös
/// [AppShell]-ben élnek, alul navigációs sávval. Első indításkor az
/// onboarding a kezdő útvonal.
GoRouter createAppRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(currentPath: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/',
          name: 'dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/accounts',
          name: 'accounts',
          builder: (context, state) => const AccountsScreen(),
        ),
        GoRoute(
          path: '/budget',
          name: 'budget',
          builder: (context, state) => const BudgetScreen(),
        ),
        GoRoute(
          path: '/transactions',
          name: 'transactions',
          builder: (context, state) => const TransactionsScreen(),
        ),
        GoRoute(
          path: '/reports',
          name: 'reports',
          builder: (context, state) => const ReportsScreen(),
        ),
      ],
    ),
    // A beállítások a shell-en kívül él: teljes képernyő, vissza-gombbal.
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
  ],
);
