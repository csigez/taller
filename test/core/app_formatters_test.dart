import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taller/core/formatting/app_formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('hu_HU');
  });

  test('formatHuf forintban, ezres tagolással formáz', () {
    // A magyar intl locale nem törhető szóközt ( ) használ ezres
    // tagolóként az összeg számjegyei között.
    expect(AppFormatters.formatHuf(1234567), '1 234 567 Ft');
  });

  test('formatDate magyar dátumformátumot ad vissza', () {
    expect(AppFormatters.formatDate(DateTime(2026, 7, 2)), '2026. 07. 02.');
  });
}
