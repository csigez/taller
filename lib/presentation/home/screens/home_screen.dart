import 'package:flutter/material.dart';

/// Fázis 1 placeholder kezdőképernyő.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Költségvetés app'),
      ),
    );
  }
}
