import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../common/app_button.dart';

class PhotoBackupCard extends StatelessWidget {
  const PhotoBackupCard({
    super.key,
    required this.enabled,
    required this.onPhone,
    required this.backedUp,
    required this.waiting,
    required this.isUploading,
    required this.isOffline,
    required this.onToggle,
    required this.onBackUpNow,
  });

  final bool enabled;
  final int onPhone;
  final int backedUp;
  final int waiting;
  final bool isUploading;
  final bool isOffline;
  final ValueChanged<bool> onToggle;
  final VoidCallback onBackUpNow;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Photo backup', style: AppTextStyles.subtitle),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Back up photos online',
                    style: AppTextStyles.label,
                  ),
                ),
                Switch(value: enabled, onChanged: onToggle),
              ],
            ),
            Text(
              'Photos stay on your phone. Turn this on to also keep a copy '
                  'online so they are not lost if you remove the app or lose '
                  'your phone.',
              style: AppTextStyles.bodyMuted,
            ),
            if (enabled) ...[
              const SizedBox(height: 12),
              Text(
                AppStrings.photosOnPhone(onPhone, backedUp, waiting),
                style: AppTextStyles.label.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              if (isOffline)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    AppStrings.waitingForInternet,
                    style: AppTextStyles.caption,
                  ),
                )
              else
                AppButton(
                  label: 'Back up now',
                  isLoading: isUploading,
                  onPressed: waiting == 0 ? null : onBackUpNow,
                ),
            ],
          ],
        ),
      ),
    );
  }
}