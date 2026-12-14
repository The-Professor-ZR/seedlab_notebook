import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/strings.dart';

class CompleteSuggestionBanner extends StatelessWidget {
  const CompleteSuggestionBanner({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: AppColors.successSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(AppStrings.completeSuggestion,
                style: AppTextStyles.label),
          ),
          TextButton(onPressed: onComplete, child: const Text('Complete')),
        ],
      ),
    );
  }
}