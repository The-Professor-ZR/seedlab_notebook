import 'package:flutter/material.dart';

Future<bool> showBackupFirstTimeDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Back up photos online?'),
        content: const Text(
          'Your photos will be copied to online storage. The app does not '
              'share the links, but anyone who has a link can open that photo. '
              'You can turn this off any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Turn on backup'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}