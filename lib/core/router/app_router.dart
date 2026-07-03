import 'package:go_router/go_router.dart';

import '../../presentation/home/screens/home_screen.dart';

/// Alkalmazás-szintű navigációs gráf. Fázis 1-ben csak egyetlen,
/// placeholder Home route létezik.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);
