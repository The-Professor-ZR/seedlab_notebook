import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/calculations/germination_calculator.dart';
import 'chart_empty.dart';

class RunningTotalChart extends StatelessWidget {
  const RunningTotalChart({
    super.key,
    required this.points,
    required this.sampleSize,
  });

  final List<RunningPoint> points;
  final int sampleSize;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const ChartEmpty();

    final spots = <FlSpot>[];
    if (points.first.day != 0) spots.add(const FlSpot(0, 0));
    for (final p in points) {
      spots.add(FlSpot(p.day.toDouble(), p.totalGerminated.toDouble()));
    }

    final lastDay = points.last.day < 1 ? 1 : points.last.day;
    final maxX = lastDay.toDouble();
    final maxY = (sampleSize < 1 ? 1 : sampleSize).toDouble();
    final xInterval = (lastDay / 5).ceil().toDouble();
    final yInterval = (maxY / 4).ceilToDouble();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (_) =>
          const FlLine(color: AppColors.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            axisNameWidget: Text('Day', style: AppTextStyles.caption),
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: xInterval,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  value.toInt().toString(),
                  style: AppTextStyles.caption.copyWith(fontSize: 12),
                ),
              ),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: yInterval,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: AppTextStyles.caption.copyWith(fontSize: 12),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: AppColors.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }
}