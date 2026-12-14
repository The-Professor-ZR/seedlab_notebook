import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/date_utils.dart';

class LastCountedLabel extends StatelessWidget {
  const LastCountedLabel({super.key, required this.date});

  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final value = date;
    final text = value == null
        ? 'No counts yet'
        : AppStrings.lastCounted(AppDateUtils.timeAgo(value));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.caption),
      ],
    );
  }
}