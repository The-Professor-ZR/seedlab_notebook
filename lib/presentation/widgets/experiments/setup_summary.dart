import 'package:flutter/material.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/enums.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/temperature.dart';
import '../../../data/model/experiment.dart';

class SetupSummary extends StatelessWidget {
  const SetupSummary({
    super.key,
    required this.experiment,
    this.tempUnit = TempUnit.celsius,
  });

  final Experiment experiment;
  final TempUnit tempUnit;

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
            Text('Test setup', style: AppTextStyles.subtitle),
            const SizedBox(height: 6),
            _row('Sample size', '${experiment.sampleSize} seeds'),
            _row('Medium', experiment.medium.label),
            _row(
              'Temperature',
              TemperatureUtils.format(experiment.temperatureC, tempUnit),
            ),
            _row('Start date', AppDateUtils.format(experiment.startDate)),
            _row('Kept in', experiment.storageCondition.label),
            _row(
              experiment.acquiredType.label,
              AppDateUtils.format(experiment.acquiredDate),
            ),
            if (experiment.notes.isNotEmpty) _row('Notes', experiment.notes),
          ],
        ),
      ),
    );
  }
}