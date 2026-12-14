import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

Future<bool> showBackupTurnOffDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Turn off backup?'),
        content: const Text(
          'New photos will stay only on this phone. Photos already backed '
              'up will stay online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep on'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Turn off'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}