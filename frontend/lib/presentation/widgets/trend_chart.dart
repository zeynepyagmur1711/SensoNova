import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ChartPoint {
  const ChartPoint({required this.x, required this.y});
  final double x;
  final double y;
}

// C4 TrendChart — stateless; fl_chart LineChart
// Performance: const constructor; rebuilds only when dataPoints changes
// Section 13: Semantics summary label for screen readers; color-blind safe (uses color + line style)
class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.dataPoints,
    required this.semanticsLabel,
    this.xLabel = '',
    this.yLabel = '',
    this.color = AppColors.regulated,
    this.showBaseline = false,
    this.baselineValue,
    this.height = 140,
  });

  final List<ChartPoint> dataPoints;
  final String semanticsLabel;
  final String xLabel;
  final String yLabel;
  final Color color;
  final bool showBaseline;
  final double? baselineValue;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (dataPoints.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text('Veri yok', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
        ),
      );
    }

    final spots = dataPoints.map((p) => FlSpot(p.x, p.y)).toList();
    final minY = dataPoints.map((p) => p.y).reduce((a, b) => a < b ? a : b);
    final maxY = dataPoints.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    final yPadding = (maxY - minY) * 0.15;

    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: LineChart(
          LineChartData(
            minY: minY - yPadding,
            maxY: maxY + yPadding,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: AppColors.cardBorder,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                axisNameWidget: yLabel.isNotEmpty
                    ? Text(yLabel, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary))
                    : null,
                sideTitles: const SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: const SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: showBaseline && baselineValue != null
                ? ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: baselineValue!,
                        color: AppColors.textSecondary.withValues(alpha: 0.5),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                        label: HorizontalLineLabel(
                          show: true,
                          labelResolver: (_) => 'Ref',
                          style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  )
                : const ExtraLinesData(),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.3,
                color: color,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: color.withValues(alpha: 0.08),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 150),
        ),
      ),
    );
  }
}
