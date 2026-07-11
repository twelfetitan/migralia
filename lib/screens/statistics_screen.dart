import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/stat_card.dart';

/// Dashboard screen with charts and summary statistics.
///
/// Displays bar chart (monthly count), line chart (intensity trend),
/// pie chart (intensity distribution), and top triggers.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => StatisticsScreenState();
}

class StatisticsScreenState extends State<StatisticsScreen> {
  final _dbHelper = DatabaseHelper();

  bool _isLoading = true;

  // Stats data
  int _totalCount = 0;
  int _thisMonthCount = 0;
  int? _daysSinceLast;
  List<MapEntry<DateTime, int>> _monthlyCounts = [];
  List<MapEntry<DateTime, double>> _monthlyIntensity = [];
  Map<String, int> _intensityDist = {};
  List<MapEntry<String, int>> _topTriggers = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  /// Public refresh method.
  void refresh() => _loadStats();

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    final now = DateTime.now();

    final results = await Future.wait([
      _dbHelper.getTotalCount(),
      _dbHelper.getCountForMonth(now.year, now.month),
      _dbHelper.getDaysSinceLastMigraine(),
      _dbHelper.getMonthlyCounts(6),
      _dbHelper.getMonthlyAverageIntensity(6),
      _dbHelper.getIntensityDistribution(),
      _dbHelper.getTopTriggers(),
    ]);

    setState(() {
      _totalCount = results[0] as int;
      _thisMonthCount = results[1] as int;
      _daysSinceLast = results[2] as int?;
      _monthlyCounts = results[3] as List<MapEntry<DateTime, int>>;
      _monthlyIntensity = results[4] as List<MapEntry<DateTime, double>>;
      _intensityDist = results[5] as Map<String, int>;
      _topTriggers = results[6] as List<MapEntry<String, int>>;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_totalCount == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bar_chart_rounded,
                size: 64,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.25),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Aún no hay datos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Registra tu primera migraña para ver estadísticas aquí.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          _buildSummaryCards(),

          const SizedBox(height: AppSpacing.lg),

          // Monthly counts bar chart
          _ChartSection(
            title: 'Migrañas por mes',
            icon: Icons.bar_chart_rounded,
            child: _buildMonthlyBarChart(),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Intensity trend line chart
          _ChartSection(
            title: 'Tendencia de intensidad',
            icon: Icons.show_chart_rounded,
            child: _buildIntensityLineChart(),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Intensity distribution pie chart
          if (_intensityDist.isNotEmpty) ...[
            _ChartSection(
              title: 'Distribución por intensidad',
              icon: Icons.pie_chart_rounded,
              child: _buildPieChart(),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Top triggers
          if (_topTriggers.isNotEmpty) ...[
            _ChartSection(
              title: 'Desencadenantes frecuentes',
              icon: Icons.flash_on_rounded,
              child: _buildTriggersChart(),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.calendar_month,
                  label: 'Este mes',
                  value: '$_thisMonthCount',
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total registradas',
                  value: '$_totalCount',
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.celebration_outlined,
                  label: 'Días sin migraña',
                  value: _daysSinceLast != null ? '$_daysSinceLast' : '—',
                  color: AppColors.intensityLow,
                  subtitle: 'racha actual',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  icon: Icons.speed,
                  label: 'Intensidad promedio',
                  value: _getAverageIntensityLabel(),
                  color: _getAverageIntensityColor(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getAverageIntensityLabel() {
    if (_monthlyIntensity.isEmpty) return '—';
    final nonZero = _monthlyIntensity.where((e) => e.value > 0).toList();
    if (nonZero.isEmpty) return '—';
    final avg = nonZero.map((e) => e.value).reduce((a, b) => a + b) /
        nonZero.length;
    if (avg <= 1.5) return 'Suave';
    if (avg <= 2.5) return 'Media';
    return 'Alta';
  }

  Color _getAverageIntensityColor() {
    final label = _getAverageIntensityLabel();
    if (label == 'Suave') return AppColors.intensityLow;
    if (label == 'Media') return AppColors.intensityMedium;
    if (label == 'Alta') return AppColors.intensityHigh;
    return AppColors.primary;
  }

  Widget _buildMonthlyBarChart() {
    final maxY = _monthlyCounts
            .map((e) => e.value)
            .fold(0, (a, b) => a > b ? a : b)
            .toDouble() +
        1;

    return AspectRatio(
      aspectRatio: 1.6,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toInt()} migrañas',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  if (value % 1 != 0) return const SizedBox.shrink();
                  return Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= _monthlyCounts.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat.MMM('es')
                          .format(_monthlyCounts[index].key)
                          .toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: _monthlyCounts.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.value.toDouble(),
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primary],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildIntensityLineChart() {
    return AspectRatio(
      aspectRatio: 1.6,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 3.5,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipRoundedRadius: 8,
              getTooltipItems: (spots) {
                return spots.map((spot) {
                  String label;
                  if (spot.y <= 0) {
                    label = 'Sin datos';
                  } else if (spot.y <= 1.5) {
                    label = 'Suave';
                  } else if (spot.y <= 2.5) {
                    label = 'Media';
                  } else {
                    label = 'Alta';
                  }
                  return LineTooltipItem(
                    label,
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  String text;
                  switch (value.toInt()) {
                    case 1:
                      text = 'Suave';
                    case 2:
                      text = 'Media';
                    case 3:
                      text = 'Alta';
                    default:
                      return const SizedBox.shrink();
                  }
                  return Text(
                    text,
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= _monthlyIntensity.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat.MMM('es')
                          .format(_monthlyIntensity[index].key)
                          .toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: _monthlyIntensity
                  .asMap()
                  .entries
                  .map(
                    (e) => FlSpot(e.key.toDouble(), e.value.value),
                  )
                  .toList(),
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppColors.primary,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.25),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    final total = _intensityDist.values.fold(0, (a, b) => a + b);

    return AspectRatio(
      aspectRatio: 1.4,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: _intensityDist.entries.map((entry) {
                  final intensity = MigraineIntensity.fromString(entry.key);
                  final pct = (entry.value / total * 100).toStringAsFixed(0);
                  return PieChartSectionData(
                    color: intensity.color,
                    value: entry.value.toDouble(),
                    title: '$pct%',
                    radius: 55,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _intensityDist.entries.map((entry) {
              final intensity = MigraineIntensity.fromString(entry.key);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: intensity.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${intensity.label} (${entry.value})',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTriggersChart() {
    final maxCount = _topTriggers.isNotEmpty
        ? _topTriggers.first.value.toDouble()
        : 1.0;

    return Column(
      children: _topTriggers.map((entry) {
        final fraction = entry.value / maxCount;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 22,
                    backgroundColor:
                        AppColors.primary.withValues(alpha: 0.08),
                    valueColor: AlwaysStoppedAnimation(
                      AppColors.chartPalette[
                          _topTriggers.indexOf(entry) %
                              AppColors.chartPalette.length],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 28,
                child: Text(
                  '${entry.value}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Reusable chart section with title and icon header.
class _ChartSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ChartSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
