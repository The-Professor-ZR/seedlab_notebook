import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/utils/temperature.dart';
import '../../../../data/model/comparison_result.dart';
import '../../../../data/model/experiment.dart';
import 'batch_chip_row.dart';

class ResultTable extends StatelessWidget {
  const ResultTable({
    super.key,
    required this.result,
    required this.tempUnit,
    required this.onBatchTap,
  });

  final ComparisonResult result;
  final TempUnit tempUnit;
  final ValueChanged<Experiment> onBatchTap;

  Widget _cell(Widget child, {Color? color}) {
    return Container(
      color: color,
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  TableRow _row(String label, List<String> values) {
    return TableRow(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      children: [
        _cell(Text(label, style: AppTextStyles.caption)),
        for (final v in values) _cell(Text(v, style: AppTextStyles.label)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final experiments = result.entries.map((e) => e.experiment).toList();

    final header = TableRow(
      children: [
        _cell(
          Text('RESULT', style: AppTextStyles.caption),
          color: AppColors.background,
        ),
        for (var i = 0; i < experiments.length; i++)
          InkWell(
            onTap: () => onBatchTap(experiments[i]),
            child: _cell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 5,
                    backgroundColor:
                    comparisonColors[i % comparisonColors.length],
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      comparisonLabel(experiments[i], experiments),
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label,
                    ),
                  ),
                ],
              ),
              color: AppColors.background,
            ),
          ),
      ],
    );

    final columns = <int, TableColumnWidth>{
      0: const FixedColumnWidth(120),
      for (var i = 0; i < experiments.length; i++)
        i + 1: const FixedColumnWidth(110),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          columnWidths: columns,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            header,
            _row(
              'Germination',
              experiments
                  .map((e) => '${e.germinationPercent.toStringAsFixed(1)}%')
                  .toList(),
            ),
            _row(
              'Average days',
              experiments
                  .map((e) => e.meanGerminationDays == null
                  ? AppStrings.notAvailable
                  : e.meanGerminationDays!.toStringAsFixed(1))
                  .toList(),
            ),
            _row(
              'Sample size',
              experiments.map((e) => '${e.sampleSize}').toList(),
            ),
            _row(
              'How kept',
              experiments.map((e) => e.storageCondition.label).toList(),
            ),
            _row(
              'Temperature',
              experiments
                  .map((e) =>
                  TemperatureUtils.format(e.temperatureC, tempUnit))
                  .toList(),
            ),
            _row(
              'Medium',
              experiments.map((e) => e.medium.label).toList(),
            ),
            _row(
              'Seed age',
              result.entries.map((e) => e.seedAgeLabel).toList(),
            ),
          ],
        ),
      ),
    );
  }
}