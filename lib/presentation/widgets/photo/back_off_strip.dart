import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';

class BackupOffStrip extends StatelessWidget {
  const BackupOffStrip({super.key, required this.onTurnOn});

  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              AppStrings.photoBackupOffStrip,
              style: AppTextStyles.caption.copyWith(color: AppColors.textDark),
            ),
          ),
          TextButton(
            onPressed: onTurnOn,
            child: const Text('Turn on backup'),
          ),
        ],
      ),
    );
  }
}