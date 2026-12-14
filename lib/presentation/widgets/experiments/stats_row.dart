
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/calculations/germination_calculator.dart';
import '../../../core/constants/strings.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({
    super.key,
    required this.result,
    required this.daysPassed,
  });

  final GerminationResult result;
  final int daysPassed;

  Widget _tile(String value, String label, {bool highlight = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: highlight ? AppColors.primary : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTextStyles.bigNumber.copyWith(
                  color: highlight ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: highlight ? Colors.white70 : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mean = result.meanGerminationDays;
    return Column(
      children: [
        Row(
          children: [
            _tile(
              '${result.germinationPercent.toStringAsFixed(1)}%',
              'Germination',
              highlight: true,
            ),
            const SizedBox(width: 12),
            _tile(
              mean == null ? AppStrings.notAvailable : mean.toStringAsFixed(1),
              'Average days',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _tile('${result.seedsLeft}', 'Seeds left'),
            const SizedBox(width: 12),
            _tile('$daysPassed', 'Days passed'),
          ],
        ),
      ],
    );
  }
}