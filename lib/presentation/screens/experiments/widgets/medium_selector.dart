import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';

class MediumSelector extends StatelessWidget {
  const MediumSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final Medium selected;
  final ValueChanged<Medium> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Medium *', style: AppTextStyles.label),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: Medium.values.map((m) {
            final isSelected = m == selected;
            return ChoiceChip(
              label: Text(m.label),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onChanged(m),
              labelStyle: AppTextStyles.label.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textDark,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}