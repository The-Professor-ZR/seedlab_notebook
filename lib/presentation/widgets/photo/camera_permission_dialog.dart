import 'package:flutter/material.dart';

import '../../../core/constants/strings.dart';

Future<bool> showCameraPermissionDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(AppStrings.cameraPermissionTitle),
        content: Text(AppStrings.cameraPermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}