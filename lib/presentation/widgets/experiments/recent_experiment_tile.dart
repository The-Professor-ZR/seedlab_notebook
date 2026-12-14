import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/enums.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/model/experiment.dart';
import '../common/status_chip.dart';

class RecentExperimentTile extends StatelessWidget {
  const RecentExperimentTile({
    super.key,
    required this.experiment,
    required this.onTap,
  });

  final Experiment experiment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = experiment.endDate ?? experiment.updatedAt;
    final verb = experiment.status == ExperimentStatus.cancelled
        ? 'Cancelled'
        : 'Completed';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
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
                      const SizedBox(height: 2),
                      Text(
                        '$verb ${AppDateUtils.format(date)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${experiment.germinationPercent.toStringAsFixed(1)}%',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StatusChip.experiment(experiment.status),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}