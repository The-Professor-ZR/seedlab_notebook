import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/strings.dart';

class SpeciesNotAvailable extends StatelessWidget {
  const SpeciesNotAvailable({
    super.key,
    required this.onRetry,
    required this.onManual,
  });

  final VoidCallback onRetry;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.warningSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_off,
                  size: 34, color: AppColors.warning),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.speciesServiceDown,
              textAlign: TextAlign.center,
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: 6),
            Text(
              'You can try again or type the plant name yourself.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
                FilledButton(
                  onPressed: onManual,
                  child: const Text('Enter name by hand'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}