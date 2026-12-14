import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';

class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDDDDDB),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: compact ? 24 : 40,
            color: AppColors.textMuted,
          ),
          if (!compact) ...[
            const SizedBox(height: 8),
            Text(AppStrings.photoNotFound, style: AppTextStyles.bodyMuted),
          ],
        ],
      ),
    );
  }
}