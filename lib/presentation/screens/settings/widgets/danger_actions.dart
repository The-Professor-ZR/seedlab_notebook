import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

class DangerActions extends StatelessWidget {
  const DangerActions({
    super.key,
    required this.onEditName,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  final VoidCallback onEditName;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(onPressed: onEditName, child: const Text('Edit name')),
        TextButton(onPressed: onLogout, child: const Text('Log out')),
        TextButton(
          onPressed: onDeleteAccount,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Delete account'),
        ),
      ],
    );
  }
}