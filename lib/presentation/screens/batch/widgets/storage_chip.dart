import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';

class StorageChips extends StatelessWidget {
  const StorageChips({
    super.key,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final StorageCondition? selected;
  final ValueChanged<StorageCondition> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kept in *', style: AppTextStyles.label),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: StorageCondition.values.map((c) {
            final isSelected = c == selected;
            return ChoiceChip(
              label: Text(c.label),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onChanged(c),
              labelStyle: AppTextStyles.label.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textDark,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            );
          }).toList(),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(errorText!, style: AppTextStyles.error),
        ],
      ],
    );
  }
}