import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/enums.dart';

class FilterChipsRow<T> extends StatelessWidget {
  const FilterChipsRow({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = values[index];
          final isSelected = value == selected;
          return Center(
            child: ChoiceChip(
              label: Text(labelOf(value)),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onSelected(value),
              labelStyle: AppTextStyles.label.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textDark,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
          );
        },
      ),
    );
  }
}

class BatchFilterChips extends StatelessWidget {
  const BatchFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final BatchFilter selected;
  final ValueChanged<BatchFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChipsRow<BatchFilter>(
      values: BatchFilter.values,
      selected: selected,
      labelOf: (f) => f.label,
      onSelected: onSelected,
    );
  }
}