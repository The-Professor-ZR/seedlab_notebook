import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';

class TempUnitSelector extends StatelessWidget {
  const TempUnitSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TempUnit value;
  final ValueChanged<TempUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Temperature unit', style: AppTextStyles.label),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<TempUnit>(
            showSelectedIcon: false,
            segments: TempUnit.values
                .map((u) => ButtonSegment<TempUnit>(
              value: u,
              label: Text(u.label),
            ))
                .toList(),
            selected: {value},
            onSelectionChanged: (s) => onChanged(s.first),
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, 48),
              selectedBackgroundColor: AppColors.primaryLight,
              selectedForegroundColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Temperatures are always saved in Celsius.',
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}