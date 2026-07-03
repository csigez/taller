import 'package:flutter/material.dart';

/// Application-wide theme definitions.
///
/// Fázis 1-ben egyetlen elsődleges színt és egy Material 3 alapú
/// világos témát biztosítunk. Sötét téma és részletes design system
/// későbbi fázisban bővíthető.
class AppTheme {
  const AppTheme._();

  static const Color primaryColor = Color(0xFF1F6F54);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      ),
    );
  }
}
