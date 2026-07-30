import '../../domain/entities/year_month.dart';

/// Hungarian display label for [YearMonth], e.g. "2026. augusztus".
///
/// Written by hand instead of `intl`'s `DateFormat.yMMMM('hu_HU')` because
/// that requires an `initializeDateFormatting('hu_HU')` call somewhere in
/// app startup that doesn't exist yet in this codebase — not worth adding
/// just for a month name when a plain lookup table does the job.
extension YearMonthLabel on YearMonth {
  static const _monthNames = [
    'január',
    'február',
    'március',
    'április',
    'május',
    'június',
    'július',
    'augusztus',
    'szeptember',
    'október',
    'november',
    'december',
  ];

  String get label => '$year. ${_monthNames[month - 1]}';
}
