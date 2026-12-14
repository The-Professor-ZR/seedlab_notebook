import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';

class AppSnackbar {
  AppSnackbar._();

  static void show(
      BuildContext context,
      String message, {
        bool isError = false,
        String? actionLabel,
        VoidCallback? onAction,
      }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: AppConstants.snackBarDuration,
        backgroundColor: isError ? AppColors.error : AppColors.success,
        content: Text(
          message,
          style: AppTextStyles.body.copyWith(color: Colors.white),
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
          label: actionLabel,
          textColor: Colors.white,
          onPressed: onAction ?? () {},
        ),
      ),
    );
  }
}