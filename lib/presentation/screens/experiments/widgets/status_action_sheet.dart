import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

enum StatusAction { complete, cancel, reopen, delete }

Future<StatusAction?> showStatusActionsSheet(
    BuildContext context, {
      required bool isRunning,
      required bool isCompleted,
    }) {
  return showModalBottomSheet<StatusAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isRunning)
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Complete experiment'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(StatusAction.complete),
            ),
          if (isRunning)
            ListTile(
              leading: const Icon(Icons.cancel_outlined),
              title: const Text('Cancel experiment'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(StatusAction.cancel),
            ),
          if (isCompleted)
            ListTile(
              leading: const Icon(Icons.lock_open_outlined),
              title: const Text('Reopen experiment'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(StatusAction.reopen),
            ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.error),
            title: Text(
              'Delete experiment',
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            ),
            onTap: () => Navigator.of(sheetContext).pop(StatusAction.delete),
          ),
        ],
      ),
    ),
  );
}