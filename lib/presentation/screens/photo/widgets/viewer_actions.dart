import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';
import '../../../widgets/common/app_button.dart';

class ViewerActions extends StatelessWidget {
  const ViewerActions({
    super.key,
    required this.status,
    required this.canEdit,
    required this.onRetry,
    required this.onDelete,
  });

  final PhotoBackupStatus status;
  final bool canEdit;
  final VoidCallback onRetry;
  final VoidCallback onDelete;

  Widget _statusLine() {
    switch (status) {
      case PhotoBackupStatus.backedUp:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check, size: 18, color: AppColors.success),
            const SizedBox(width: 6),
            Text('Backed up',
                style: AppTextStyles.label.copyWith(color: AppColors.success)),
          ],
        );
      case PhotoBackupStatus.uploadFailed:
        return Text('Upload failed',
            style: AppTextStyles.label.copyWith(color: AppColors.error));
      case PhotoBackupStatus.uploading:
        return Text('Uploading',
            style: AppTextStyles.label.copyWith(color: AppColors.running));
      case PhotoBackupStatus.onPhone:
        return Text('On phone', style: AppTextStyles.label);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _statusLine(),
        if (status == PhotoBackupStatus.uploadFailed) ...[
          const SizedBox(height: 10),
          AppButton(label: 'Retry upload', onPressed: onRetry),
        ],
        if (canEdit) ...[
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            label: Text(
              'Delete photo',
              style: AppTextStyles.label.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }
}