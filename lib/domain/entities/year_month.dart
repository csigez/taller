class YearMonth implements Comparable<YearMonth> {
  final int year;
  final int month; // 1–12

  const YearMonth(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'Month must be between 1 and 12');

  static YearMonth fromDateTime(DateTime dt) => YearMonth(dt.year, dt.month);

  bool isAtOrBefore(YearMonth other) => compareTo(other) <= 0;

  YearMonth get next =>
      month == 12 ? YearMonth(year + 1, 1) : YearMonth(year, month + 1);

  YearMonth get previous =>
      month == 1 ? YearMonth(year - 1, 12) : YearMonth(year, month - 1);

  @override
  int compareTo(YearMonth other) {
    if (year != other.year) return year.compareTo(other.year);
    return month.compareTo(other.month);
  }

  @override
  bool operator ==(Object other) =>
      other is YearMonth && year == other.year && month == other.month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}
