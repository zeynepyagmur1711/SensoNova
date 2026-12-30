import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/intervention_event.dart';
import '../../providers/intervention_history_provider.dart';
import '../../widgets/figma/figma_badge.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_info_box.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_pill_filter.dart';
import '../../widgets/figma/figma_screen_header.dart';

enum _ProgressRange { week, month, year }

final _progressRangeProvider = StateProvider<_ProgressRange>(
  (ref) => _ProgressRange.week,
);

class ProgressTrackingScreen extends ConsumerWidget {
  const ProgressTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(interventionHistoryProvider);
    final selectedRange = ref.watch(_progressRangeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.progress_title,
            subtitle: l10n.progress_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: historyAsync.when(
              data: (events) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SummaryCards(
                    events: events,
                    l10n: l10n,
                    range: selectedRange,
                  ),
                  const SizedBox(height: 20),
                  FigmaPillFilter<_ProgressRange>(
                    options: [
                      (_ProgressRange.week, l10n.progress_filter_week),
                      (_ProgressRange.month, l10n.progress_filter_month),
                      (_ProgressRange.year, l10n.progress_filter_year),
                    ],
                    selected: selectedRange,
                    onSelected: (range) => ref
                        .read(_progressRangeProvider.notifier)
                        .state = range,
                  ),
                  const SizedBox(height: 8),
                  _EffectivenessChartCard(
                    events: events,
                    l10n: l10n,
                    range: selectedRange,
                  ),
                  const SizedBox(height: 20),
                  _FrequencyChartCard(
                    events: events,
                    l10n: l10n,
                    range: selectedRange,
                  ),
                  const SizedBox(height: 20),
                  _RecoveryChartCard(
                    events: events,
                    l10n: l10n,
                    range: selectedRange,
                  ),
                  const SizedBox(height: 20),
                  _InsightsCard(events: events, l10n: l10n),
                  const SizedBox(height: 20),
                  Text(
                    l10n.dashboard_disclaimer,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  l10n.history_loadError,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({
    required this.events,
    required this.l10n,
    required this.range,
  });

  final List<InterventionEvent> events;
  final AppLocalizations l10n;
  final _ProgressRange range;

  @override
  Widget build(BuildContext context) {
    final data = _buildPeriodData(range, events);
    final total = data.currentBuckets.fold<int>(0, (s, b) => s + b.length);
    final improved = data.currentBuckets.fold<int>(
      0,
      (s, b) => s + b.where((e) => e.outcomeStatus == InterventionOutcome.improved).length,
    );
    final avgEffectiveness = _avgEffectiveness(
      data.currentBuckets.expand((b) => b).toList(),
    );

    final prevTotal = data.previousBuckets.fold<int>(0, (s, b) => s + b.length);
    final prevImproved = data.previousBuckets.fold<int>(
      0,
      (s, b) => s + b.where((e) => e.outcomeStatus == InterventionOutcome.improved).length,
    );
    final prevAvgEffectiveness = _avgEffectiveness(
      data.previousBuckets.expand((b) => b).toList(),
    );

    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            label: l10n.progress_totalEvents,
            value: '$total',
            color: AppColors.gradientStart,
            icon: Icons.calendar_today_outlined,
            trend: _trend(total, prevTotal),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            label: l10n.progress_improvedEvents,
            value: '$improved',
            color: AppColors.success,
            icon: Icons.trending_up,
            trend: _trend(improved, prevImproved),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MetricCard(
            label: l10n.progress_avgEffectiveness,
            value: '${avgEffectiveness.round()}%',
            color: AppColors.supportActive,
            icon: Icons.speed_outlined,
            trend: _trendDouble(avgEffectiveness, prevAvgEffectiveness),
          ),
        ),
      ],
    );
  }
}

enum _Trend { up, down, flat }

_Trend? _trend(int current, int previous) {
  if (previous == 0) return current > 0 ? _Trend.up : null;
  if (current > previous) return _Trend.up;
  if (current < previous) return _Trend.down;
  return _Trend.flat;
}

_Trend? _trendDouble(double current, double previous) {
  const epsilon = 1.0;
  if (previous <= 0) return current > epsilon ? _Trend.up : null;
  if (current > previous + epsilon) return _Trend.up;
  if (current < previous - epsilon) return _Trend.down;
  return _Trend.flat;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.trend,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final _Trend? trend;

  @override
  Widget build(BuildContext context) {
    return FigmaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          FigmaIconContainer(
            icon: icon,
            color: color,
            size: 38,
            iconSize: 20,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: AppTextStyles.headlineSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (trend != null) ...[
                const SizedBox(width: 6),
                Icon(
                  _trendIcon(trend!),
                  color: _trendColor(trend!, color),
                  size: 18,
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

IconData _trendIcon(_Trend trend) {
  switch (trend) {
    case _Trend.up:
      return Icons.trending_up;
    case _Trend.down:
      return Icons.trending_down;
    case _Trend.flat:
      return Icons.trending_flat;
  }
}

Color _trendColor(_Trend trend, Color positiveColor) {
  switch (trend) {
    case _Trend.up:
      return positiveColor;
    case _Trend.down:
      return AppColors.error;
    case _Trend.flat:
      return AppColors.textSecondary;
  }
}

class _PeriodData {
  _PeriodData({
    required this.labels,
    required this.currentBuckets,
    required this.previousBuckets,
  });

  final List<String> labels;
  final List<Iterable<InterventionEvent>> currentBuckets;
  final List<Iterable<InterventionEvent>> previousBuckets;
}

_PeriodData _buildPeriodData(
  _ProgressRange range,
  List<InterventionEvent> events,
) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  switch (range) {
    case _ProgressRange.week:
      final days = List.generate(
        7,
        (i) => today.subtract(Duration(days: 6 - i)),
      );
      return _PeriodData(
        labels: days.map((d) => DateFormat.E().format(d)).toList(),
        currentBuckets: days
            .map((day) => events.where((e) => _isSameDay(e.detectedAt, day)))
            .toList(),
        previousBuckets: days
            .map(
              (day) => events.where(
                (e) => _isSameDay(
                  e.detectedAt,
                  day.subtract(const Duration(days: 7)),
                ),
              ),
            )
            .toList(),
      );
    case _ProgressRange.month:
      final weeks = List.generate(4, (i) {
        final end = today.subtract(Duration(days: 7 * i));
        final start = end.subtract(const Duration(days: 6));
        return (start, end);
      }).reversed.toList();
      return _PeriodData(
        labels: List.generate(4, (i) => 'W${i + 1}'),
        currentBuckets: weeks
            .map((w) => events.where((e) => _isInRange(e.detectedAt, w.$1, w.$2)))
            .toList(),
        previousBuckets: weeks
            .map(
              (w) => events.where(
                (e) => _isInRange(
                  e.detectedAt,
                  w.$1.subtract(const Duration(days: 28)),
                  w.$2.subtract(const Duration(days: 28)),
                ),
              ),
            )
            .toList(),
      );
    case _ProgressRange.year:
      final months = List.generate(12, (i) {
        final month = today.month - i;
        final year = today.year + (month - 1) ~/ 12;
        final normalizedMonth = ((month - 1) % 12) + 1;
        return DateTime(year, normalizedMonth, 1);
      }).reversed.toList();
      return _PeriodData(
        labels: months.map((m) => DateFormat.MMM().format(m)).toList(),
        currentBuckets: months
            .map(
              (m) => events.where(
                (e) => e.detectedAt.year == m.year && e.detectedAt.month == m.month,
              ),
            )
            .toList(),
        previousBuckets: months
            .map(
              (m) => events.where(
                (e) =>
                    e.detectedAt.year == m.year - 1 &&
                    e.detectedAt.month == m.month,
              ),
            )
            .toList(),
      );
  }
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _isInRange(DateTime dt, DateTime start, DateTime end) {
  final d = DateTime(dt.year, dt.month, dt.day);
  return !d.isBefore(start) && !d.isAfter(end);
}

double _avgEffectiveness(List<InterventionEvent> bucket) {
  final withData = bucket.where((e) => e.effectivenessPct != null).toList();
  if (withData.isEmpty) return 0;
  return withData.map((e) => e.effectivenessPct!).fold<double>(0, (a, b) => a + b) /
      withData.length;
}

double _avgRecoveryMinutes(List<InterventionEvent> bucket) {
  final withData = bucket.where((e) => e.recoveryTimeSec != null).toList();
  if (withData.isEmpty) return 0;
  return withData.map((e) => e.recoveryTimeSec! / 60).fold<double>(0, (a, b) => a + b) /
      withData.length;
}

class _EffectivenessChartCard extends StatelessWidget {
  const _EffectivenessChartCard({
    required this.events,
    required this.l10n,
    required this.range,
  });

  final List<InterventionEvent> events;
  final AppLocalizations l10n;
  final _ProgressRange range;

  @override
  Widget build(BuildContext context) {
    final data = _buildPeriodData(range, events);
    final spots = data.currentBuckets.asMap().entries.map((entry) {
      final bucket = entry.value.toList();
      final avg = _avgEffectiveness(bucket);
      return FlSpot(entry.key.toDouble(), avg.clamp(0, 100));
    }).toList();
    final avg = spots.isEmpty
        ? 0.0
        : spots.map((s) => s.y).fold<double>(0, (a, b) => a + b) / spots.length;

    return _LineChartCard(
      title: l10n.progress_chart_effectiveness,
      subtitle: l10n.progress_weeklySubtitle,
      badge: '${l10n.progress_avg} ${avg.round()}%',
      yLabel: (value) => '${value.toInt()}%',
      maxY: 100,
      spots: spots,
      labels: data.labels,
      emptyMessage: l10n.progress_noData,
    );
  }
}

class _FrequencyChartCard extends StatelessWidget {
  const _FrequencyChartCard({
    required this.events,
    required this.l10n,
    required this.range,
  });

  final List<InterventionEvent> events;
  final AppLocalizations l10n;
  final _ProgressRange range;

  @override
  Widget build(BuildContext context) {
    final data = _buildPeriodData(range, events);
    final counts = data.currentBuckets.map((b) => b.length).toList();
    final maxCount = counts.isEmpty ? 0 : counts.reduce((a, b) => a > b ? a : b);

    return _BarChartCard(
      title: l10n.progress_chart_frequency,
      subtitle: l10n.progress_chart_frequencySubtitle(
        range == _ProgressRange.year
            ? l10n.progress_period_month
            : range == _ProgressRange.month
                ? l10n.progress_period_week
                : l10n.progress_period_day,
      ),
      counts: counts,
      labels: data.labels,
      maxY: (maxCount < 5 ? 5 : maxCount + 1).toDouble(),
      emptyMessage: l10n.progress_noData,
    );
  }
}

class _RecoveryChartCard extends StatelessWidget {
  const _RecoveryChartCard({
    required this.events,
    required this.l10n,
    required this.range,
  });

  final List<InterventionEvent> events;
  final AppLocalizations l10n;
  final _ProgressRange range;

  @override
  Widget build(BuildContext context) {
    final data = _buildPeriodData(range, events);
    final spots = data.currentBuckets.asMap().entries.map((entry) {
      final bucket = entry.value.toList();
      final avg = _avgRecoveryMinutes(bucket);
      return FlSpot(entry.key.toDouble(), avg);
    }).toList();
    final values = spots.map((s) => s.y).toList();
    final maxY = values.isEmpty
        ? 10.0
        : values.reduce((a, b) => a > b ? a : b);
    final paddedMaxY = (maxY < 5 ? 5 : maxY * 1.2).ceil().toDouble();

    return _LineChartCard(
      title: l10n.progress_chart_recovery,
      subtitle: l10n.progress_chart_recoverySubtitle(
        range == _ProgressRange.year
            ? l10n.progress_period_month
            : range == _ProgressRange.month
                ? l10n.progress_period_week
                : l10n.progress_period_day,
      ),
      badge: '${l10n.progress_avg} ${values.isEmpty ? 0 : (values.fold<double>(0, (a, b) => a + b) / values.length).round()} ${l10n.progress_minutesShort}',
      yLabel: (value) => '${value.toInt()} ${l10n.progress_minutesShort}',
      maxY: paddedMaxY,
      spots: spots,
      labels: data.labels,
      emptyMessage: l10n.progress_noData,
    );
  }
}

class _LineChartCard extends StatelessWidget {
  const _LineChartCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.yLabel,
    required this.maxY,
    required this.spots,
    required this.labels,
    required this.emptyMessage,
  });

  final String title;
  final String subtitle;
  final String badge;
  final String Function(double) yLabel;
  final double maxY;
  final List<FlSpot> spots;
  final List<String> labels;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final hasData = spots.any((s) => s.y > 0);

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              FigmaBadge(
                label: badge,
                color: AppColors.regulated,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: !hasData
                ? Center(
                    child: Text(
                      emptyMessage,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: AppColors.cardBorder,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            interval: maxY / 4,
                            getTitlesWidget: (value, _) => Text(
                              yLabel(value),
                              style: AppTextStyles.labelSmall,
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, _) {
                              final index = value.toInt();
                              if (index < 0 || index >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  labels[index],
                                  style: AppTextStyles.labelSmall,
                                ),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineTouchData: LineTouchData(enabled: true),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: AppColors.gradientStart,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (_, __, ___, ____) =>
                                FlDotCirclePainter(
                              radius: 4,
                              color: AppColors.gradientStart,
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.gradientStart.withValues(alpha: 0.25),
                                AppColors.gradientEnd.withValues(alpha: 0.05),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BarChartCard extends StatelessWidget {
  const _BarChartCard({
    required this.title,
    required this.subtitle,
    required this.counts,
    required this.labels,
    required this.maxY,
    required this.emptyMessage,
  });

  final String title;
  final String subtitle;
  final List<int> counts;
  final List<String> labels;
  final double maxY;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final hasData = counts.any((c) => c > 0);

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: !hasData
                ? Center(
                    child: Text(
                      emptyMessage,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : BarChart(
                    BarChartData(
                      minY: 0,
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: AppColors.cardBorder,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            interval: maxY / 4,
                            getTitlesWidget: (value, _) => Text(
                              value.toInt().toString(),
                              style: AppTextStyles.labelSmall,
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, _) {
                              final index = value.toInt();
                              if (index < 0 || index >= labels.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  labels[index],
                                  style: AppTextStyles.labelSmall,
                                ),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barTouchData: BarTouchData(enabled: true),
                      barGroups: counts.asMap().entries.map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.toDouble(),
                              color: AppColors.supportActive,
                              width: 16,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InsightsCard extends StatelessWidget {
  const _InsightsCard({required this.events, required this.l10n});

  final List<InterventionEvent> events;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final total = events.length;
    final improved = events
        .where((e) => e.outcomeStatus == InterventionOutcome.improved)
        .length;
    final rate = total == 0 ? 0 : (improved / total * 100).round();

    return FigmaGradientInfoBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FigmaIconContainer(
                icon: Icons.lightbulb_outline,
                color: AppColors.mildElevated,
              ),
              const SizedBox(width: 12),
              Text(
                l10n.progress_insights_title,
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InsightRow(
            label: l10n.progress_improvementRate,
            value: '$rate%',
            progress: rate / 100,
          ),
          const SizedBox(height: 14),
          _InsightRow(
            label: l10n.progress_sessionsThisPeriod,
            value: '$total',
            progress: (total / 20).clamp(0.0, 1.0),
            color: AppColors.supportActive,
          ),
          const SizedBox(height: 14),
          Text(
            rate >= 70
                ? l10n.progress_insight_good
                : rate >= 40
                    ? l10n.progress_insight_moderate
                    : l10n.progress_insight_low,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.label,
    required this.value,
    required this.progress,
    this.color,
  });

  final String label;
  final String value;
  final double progress;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.cardBorder,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? AppColors.gradientStart,
            ),
          ),
        ),
      ],
    );
  }
}
