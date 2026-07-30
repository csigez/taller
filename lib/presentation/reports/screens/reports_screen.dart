import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/category_repository_impl.dart';
import '../../../data/repositories/transaction_repository_impl.dart';
import '../../../domain/entities/category_spending.dart';
import '../../../domain/entities/year_month.dart';
import '../../../domain/usecases/get_monthly_spending_by_category.dart';
import '../../budget/year_month_label.dart';

/// Riportok képernyő. Szándékosan nincs mögötte BLoC: csak olvas, nincs
/// mutáció vagy több képernyőt érintő állapot — egy saját state-tel
/// rendelkező widget kevesebb boilerplate-tel adja ugyanazt.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  /// How many months the trend line chart looks back (including the
  /// selected month).
  static const trendMonthCount = 6;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportData {
  final List<CategorySpending> categorySpending;

  /// Total spending per month, oldest first, ending with the selected month.
  final List<(YearMonth, int)> trend;

  const _ReportData({required this.categorySpending, required this.trend});
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final GetMonthlySpendingByCategory _getMonthlySpendingByCategory;
  YearMonth _month = YearMonth.fromDateTime(DateTime.now());
  late Future<_ReportData> _dataFuture;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final database = context.read<AppDatabase>();
    _getMonthlySpendingByCategory = GetMonthlySpendingByCategory(
      categoryRepository: CategoryRepositoryImpl(database.categoriesDao),
      transactionRepository: TransactionRepositoryImpl(
        database.transactionsDao,
      ),
    );
    _dataFuture = _load();
  }

  Future<_ReportData> _load() async {
    final categorySpending = await _getMonthlySpendingByCategory(_month);

    var month = _month;
    final months = <YearMonth>[];
    for (var i = 0; i < ReportsScreen.trendMonthCount; i++) {
      months.insert(0, month);
      month = month.previous;
    }
    final trend = <(YearMonth, int)>[];
    for (final m in months) {
      final spending = m == _month
          ? categorySpending
          : await _getMonthlySpendingByCategory(m);
      trend.add((m, spending.fold(0, (sum, s) => sum + s.spent)));
    }

    return _ReportData(categorySpending: categorySpending, trend: trend);
  }

  void _changeMonth(YearMonth month) {
    setState(() {
      _month = month;
      _dataFuture = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reportsTitle)),
      body: FutureBuilder<_ReportData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(context.l10n.errorWithMessage('${snapshot.error}')),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: context.l10n.previousMonth,
                    onPressed: () => _changeMonth(_month.previous),
                  ),
                  SizedBox(
                    width: 160,
                    child: Text(
                      _month.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    tooltip: context.l10n.nextMonth,
                    onPressed: () => _changeMonth(_month.next),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.spendingByCategory,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              _CategorySpendingChart(spending: data.categorySpending),
              const SizedBox(height: 24),
              Text(
                context.l10n.spendingLastMonths(ReportsScreen.trendMonthCount),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              _SpendingTrendChart(trend: data.trend),
            ],
          );
        },
      ),
    );
  }
}

const _chartColors = [
  Colors.blue,
  Colors.orange,
  Colors.green,
  Colors.purple,
  Colors.teal,
  Colors.red,
  Colors.brown,
  Colors.indigo,
];

class _CategorySpendingChart extends StatelessWidget {
  final List<CategorySpending> spending;

  const _CategorySpendingChart({required this.spending});

  @override
  Widget build(BuildContext context) {
    if (spending.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text(context.l10n.noSpendingThisMonth)),
      );
    }

    final total = spending.fold(0, (sum, s) => sum + s.spent);

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: [
                for (final (index, item) in spending.indexed)
                  PieChartSectionData(
                    value: item.spent.toDouble(),
                    color: _chartColors[index % _chartColors.length],
                    title: total == 0
                        ? ''
                        : '${(item.spent * 100 / total).round()}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final (index, item) in spending.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _chartColors[index % _chartColors.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.category?.name ?? context.l10n.uncategorized,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(AppFormatters.formatHuf(item.spent)),
              ],
            ),
          ),
      ],
    );
  }
}

class _SpendingTrendChart extends StatelessWidget {
  final List<(YearMonth, int)> trend;

  const _SpendingTrendChart({required this.trend});

  @override
  Widget build(BuildContext context) {
    if (trend.every((point) => point.$2 == 0)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(context.l10n.noSpendingRecentMonths),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: LineChart(
          LineChartData(
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (final (index, point) in trend.indexed)
                    FlSpot(index.toDouble(), point.$2.toDouble()),
                ],
                isCurved: false,
                color: Theme.of(context).colorScheme.primary,
                dotData: const FlDotData(show: true),
              ),
            ],
            minY: 0,
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 56,
                  getTitlesWidget: (value, meta) => Text(
                    NumberFormatShort.format(value),
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    if (index < 0 || index >= trend.length) {
                      return const SizedBox.shrink();
                    }
                    final month = trend[index].$1;
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${month.month}.',
                        style: const TextStyle(fontSize: 10),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact axis labels for the trend chart, e.g. 150000 -> "150 e".
class NumberFormatShort {
  static String format(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)} M';
    }
    if (value >= 1000) return '${(value / 1000).round()} e';
    return value.round().toString();
  }
}
