import 'package:flutter_test/flutter_test.dart';
import 'package:taller/domain/entities/year_month.dart';

void main() {
  group('YearMonth.next', () {
    test('advances within the same year', () {
      expect(const YearMonth(2026, 5).next, const YearMonth(2026, 6));
    });

    test('rolls over into the next year after December', () {
      expect(const YearMonth(2026, 12).next, const YearMonth(2027, 1));
    });
  });

  group('YearMonth.previous', () {
    test('goes back within the same year', () {
      expect(const YearMonth(2026, 5).previous, const YearMonth(2026, 4));
    });

    test('rolls back into the previous year before January', () {
      expect(const YearMonth(2026, 1).previous, const YearMonth(2025, 12));
    });
  });
}
