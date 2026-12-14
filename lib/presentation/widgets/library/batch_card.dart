import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/enums.dart';
import '../../../core/constants/strings.dart';
import '../../../data/model/batch.dart';

class BatchCard extends StatelessWidget {
  const BatchCard({super.key, required this.batch, required this.onTap});

  final Batch batch;
  final VoidCallback onTap;

  IconData get _icon {
    switch (batch.storageCondition) {
      case StorageCondition.freezer:
        return Icons.ac_unit;
      case StorageCondition.fridge:
        return Icons.kitchen_outlined;
      case StorageCondition.room:
      case StorageCondition.coolCupboard:
        return Icons.inventory_2_outlined;
      case StorageCondition.other:
        return Icons.eco_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      batch.storageCondition.label,
      if (batch.quantityOnHand != null) '${batch.quantityOnHand} seeds',
      batch.experimentCount == 0
          ? 'No experiments'
          : batch.experimentCount == 1
          ? '1 experiment'
          : '${batch.experimentCount} experiments',
    ];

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
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        batch.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.subtitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      if (!batch.verified || batch.archived) ...[
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (!batch.verified) AppStrings.notChecked,
                            if (batch.archived) 'Archived',
                          ].join(' · '),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}