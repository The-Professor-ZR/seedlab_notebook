import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/enums.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    required this.background,
  });

  factory StatusChip.experiment(ExperimentStatus status) {
    switch (status) {
      case ExperimentStatus.running:
        return StatusChip(
          label: status.label,
          color: AppColors.running,
          background: AppColors.runningSurface,
        );
      case ExperimentStatus.completed:
        return StatusChip(
          label: status.label,
          color: AppColors.success,
          background: AppColors.successSurface,
        );
      case ExperimentStatus.cancelled:
        return StatusChip(
          label: status.label,
          color: AppColors.textMuted,
          background: AppColors.offlineBar,
        );
    }
  }

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}