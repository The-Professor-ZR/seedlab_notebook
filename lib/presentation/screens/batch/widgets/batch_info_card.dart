import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/calculations/seed_age.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/model/batch.dart';
import '../../../widgets/common/status_chip.dart';

class BatchInfoCard extends StatelessWidget {
  const BatchInfoCard({super.key, required this.batch});

  final Batch batch;

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: AppTextStyles.caption),
          ),
          Expanded(child: Text(value, style: AppTextStyles.label)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(batch.displayName, style: AppTextStyles.title),
            if (batch.archived) ...[
              const SizedBox(height: 6),
              const StatusChip(
                label: 'Archived',
                color: AppColors.textMuted,
                background: AppColors.offlineBar,
              ),
            ],
            const SizedBox(height: 8),
            _row(
              'Plant',
              batch.verified
                  ? batch.species
                  : '${batch.species} (${AppStrings.notChecked})',
            ),
            if (batch.variety.isNotEmpty) _row('Type', batch.variety),
            if (batch.source.isNotEmpty) _row('Source', batch.source),
            _row(
              batch.acquiredType.label,
              AppDateUtils.format(batch.acquiredDate),
            ),
            _row(
              'Seed age',
              SeedAge.label(
                acquiredDate: batch.acquiredDate,
                asOf: DateTime.now(),
                isCollected: batch.acquiredType == AcquiredType.collected,
              ),
            ),
            _row('Kept in', batch.storageCondition.label),
            _row(
              'In stock',
              batch.quantityOnHand == null
                  ? 'Not entered'
                  : '${batch.quantityOnHand} seeds',
            ),
            if (batch.storageNotes.isNotEmpty)
              _row('Notes', batch.storageNotes),
          ],
        ),
      ),
    );
  }
}