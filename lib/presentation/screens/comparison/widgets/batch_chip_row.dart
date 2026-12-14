import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../data/model/experiment.dart';

const List<Color> comparisonColors = [
  AppColors.chartFridge,
  AppColors.chartShelf,
  AppColors.running,
  Color(0xFF8E24AA),
];

String comparisonLabel(Experiment e, List<Experiment> all) {
  final base = e.storageCondition.label;
  final duplicate =
      all.where((o) => o.storageCondition == e.storageCondition).length > 1;
  return duplicate ? '$base (${AppDateUtils.format(e.startDate)})' : base;
}

class BatchChipRow extends StatelessWidget {
  const BatchChipRow({
    super.key,
    required this.selected,
    required this.onRemove,
    this.onAdd,
  });

  final List<Experiment> selected;
  final ValueChanged<Experiment> onRemove;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < selected.length; i++)
          InputChip(
            avatar: CircleAvatar(
              radius: 6,
              backgroundColor: comparisonColors[i % comparisonColors.length],
            ),
            label: Text('${comparisonLabel(selected[i], selected)} batch'),
            onDeleted: () => onRemove(selected[i]),
            deleteButtonTooltipMessage: 'Remove',
          ),
        if (onAdd != null)
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('Add batch'),
            onPressed: onAdd,
          ),
      ],
    );
  }
}