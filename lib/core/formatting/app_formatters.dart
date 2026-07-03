import 'package:intl/intl.dart';

/// Magyar konvenciót követő szám- és dátumformázók, HUF alapú megjelenítéshez.
class AppFormatters {
  const AppFormatters._();

  static const String _locale = 'hu_HU';

  /// Egész forint összeg formázása, pl. 1234567 -> "1 234 567 Ft".
  static final NumberFormat _hufFormat = NumberFormat.currency(
    locale: _locale,
    symbol: 'Ft',
    decimalDigits: 0,
    customPattern: '#,##0 ¤',
  );

  /// Rövid dátum formátum, pl. 2026. 07. 02.
  static final DateFormat _shortDateFormat = DateFormat.yMd(_locale);

  static String formatHuf(num amount) => _hufFormat.format(amount);

  static String formatDate(DateTime date) => _shortDateFormat.format(date);
}
