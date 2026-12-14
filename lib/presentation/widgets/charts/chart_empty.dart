import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class ChartEmpty extends StatelessWidget {
  const ChartEmpty({super.key, this.message = 'No data yet'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.show_chart, size: 32, color: AppColors.textMuted),
          const SizedBox(height: 8),
          Text(message, style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}