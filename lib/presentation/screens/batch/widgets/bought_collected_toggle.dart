import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';

class BoughtCollectedToggle extends StatelessWidget {
  const BoughtCollectedToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AcquiredType value;
  final ValueChanged<AcquiredType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How did you get them?', style: AppTextStyles.label),
        const SizedBox(height: 6),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<AcquiredType>(
            showSelectedIcon: false,
            segments: AcquiredType.values
                .map((t) => ButtonSegment<AcquiredType>(
              value: t,
              label: Text(t.label),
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
      ],
    );
  }
}