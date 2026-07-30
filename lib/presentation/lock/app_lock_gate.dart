// Flutter's shortcuts library also exports a `LockState` — hide it so the
// lock bloc's state type wins.
import 'package:flutter/material.dart' hide LockState;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/lock_bloc.dart';
import 'screens/lock_screen.dart';

/// Wraps the whole app (via `MaterialApp.router`'s `builder`): shows the
/// [LockScreen] instead of the app while locked, and re-locks when the app
/// returns from the background.
class AppLockGate extends StatefulWidget {
  final Widget child;

  const AppLockGate({super.key, required this.child});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<LockBloc>().add(const AppReturnedToForeground());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LockBloc, LockState>(
      builder: (context, state) {
        return switch (state) {
          LockChecking() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          // The gate lives above the app's Navigator (MaterialApp.builder),
          // so it must provide its own Navigator: text fields need an
          // Overlay ancestor. The inner BlocBuilder keeps the PIN-error
          // state updates flowing without recreating the route.
          Locked() => Navigator(
            onGenerateRoute: (_) => MaterialPageRoute(
              builder: (_) => BlocBuilder<LockBloc, LockState>(
                builder: (context, state) => state is Locked
                    ? LockScreen(lockState: state)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
          LockNotRequired() || LockUnlocked() => widget.child,
        };
      },
    );
  }
}
