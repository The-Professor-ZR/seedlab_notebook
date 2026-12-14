import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../common/app_button.dart';

class BackupProgressSheet extends StatelessWidget {
  const BackupProgressSheet({
    super.key,
    required this.done,
    required this.total,
    required this.onClose,
  });

  final int done;
  final int total;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final finished = total > 0 && done >= total;

    return Material(
      color: AppColors.card,
      elevation: 8,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                finished ? 'Backup finished' : AppStrings.backingUp(total),
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: value, minHeight: 6),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.backupProgress(done, total),
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 14),
              AppButton(label: 'Close', onPressed: onClose),
            ],
          ),
        ),
      ),
    );
  }
}