
import 'package:flutter/material.dart';

import '../../../app/theme/app_text_styles.dart';

class LegendItem {
  const LegendItem({required this.label, required this.color});

  final String label;
  final Color color;
}

class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.items});

  final List<LegendItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: items
          .map(
            (item) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: item.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(item.label, style: AppTextStyles.caption),
          ],
        ),
      )
          .toList(),
    );
  }
}