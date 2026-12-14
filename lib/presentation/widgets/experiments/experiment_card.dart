import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/calculations/germination_calculator.dart';
import '../../../data/model/experiment.dart';
import '../common/status_chip.dart';
import 'last_counted_label.dart';

class ExperimentCard extends StatelessWidget {
  const ExperimentCard({
    super.key,
    required this.experiment,
    required this.onTap,
  });

  final Experiment experiment;
  final VoidCallback onTap;

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTextStyles.subtitle.copyWith(color: AppColors.primary),
          ),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = experiment.lastObservationDate;
    final lastDay = last == null
        ? '-'
        : 'Day ${GerminationCalculator.dayNumber(experiment.startDate, last)}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          experiment.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.subtitle,
                        ),
                        Text(
                          '${experiment.medium.label} · '
                              '${experiment.sampleSize} seeds',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  StatusChip.experiment(experiment.status),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _stat(
                      '${experiment.germinationPercent.toStringAsFixed(1)}%',
                      'germinated',
                    ),
                    _stat('${experiment.seedsLeft}', 'seeds left'),
                    _stat(lastDay, 'last counted'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              LastCountedLabel(date: last),
            ],
          ),
        ),
      ),
    );
  }
}



