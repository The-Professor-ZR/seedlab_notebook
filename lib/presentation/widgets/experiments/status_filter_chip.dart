import 'package:flutter/material.dart';

import '../../../core/constants/enums.dart';
import '../library/filter_chips.dart';

class StatusFilterChips extends StatelessWidget {
  const StatusFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ExperimentFilter selected;
  final ValueChanged<ExperimentFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChipsRow<ExperimentFilter>(
      values: ExperimentFilter.values,
      selected: selected,
      labelOf: (f) => f.label,
      onSelected: onSelected,
    );
  }
}