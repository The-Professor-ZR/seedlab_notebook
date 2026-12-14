import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/constants/enums.dart';

class PhotoStatusBadge extends StatelessWidget {
  const PhotoStatusBadge({super.key, required this.status});

  final PhotoBackupStatus status;

  Color get _color {
    switch (status) {
      case PhotoBackupStatus.onPhone:
        return const Color(0xFF616161);
      case PhotoBackupStatus.uploading:
        return AppColors.running;
      case PhotoBackupStatus.backedUp:
        return AppColors.success;
      case PhotoBackupStatus.uploadFailed:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}