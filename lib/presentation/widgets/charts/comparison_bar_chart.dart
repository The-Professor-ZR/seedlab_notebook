import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import 'chart_empty.dart';

class ComparisonBarData {
  const ComparisonBarData({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class ComparisonBarChart extends StatelessWidget {
  const ComparisonBarChart({super.key, required this.bars});

  final List<ComparisonBarData> bars;

  @override
  Widget build(BuildContext context) {
    if (bars.isEmpty) return const ChartEmpty();

    return LayoutBuilder(
      builder: (context, constraints) {
        const labelArea = 22.0;
        const valueArea = 22.0;
        const axisWidth = 40.0;
        final plotHeight = constraints.maxHeight - labelArea - valueArea;

        Widget gridLine(String text, double fraction) {
          return Positioned(
            left: 0,
            right: 0,
            bottom: labelArea + plotHeight * fraction,
            child: Row(
              children: [
                SizedBox(
                  width: axisWidth,
                  child: Text(text, style: AppTextStyles.caption),
                ),
                const Expanded(
                  child: Divider(height: 1, color: AppColors.border),
                ),
              ],
            ),
          );
        }

        return Stack(
          children: [
            gridLine('0%', 0),
            gridLine('50%', 0.5),
            gridLine('100%', 1),
            Positioned.fill(
              left: axisWidth,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: bars.map((bar) {
                  final fraction = (bar.value / 100).clamp(0.0, 1.0);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: valueArea,
                        child: Text(
                          '${bar.value.toStringAsFixed(0)}%',
                          style: AppTextStyles.label,
                        ),
                      ),
                      SizedBox(
                        height: plotHeight * fraction,
                        child: Container(
                          width: 36,
                          decoration: BoxDecoration(
                            color: bar.color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: labelArea,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            bar.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}