import 'dart:io';

import 'package:flutter/material.dart';
import 'package:seedlab_notebook/presentation/widgets/photo/photo_placeholder.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/enums.dart';
import '../../../data/model/observation_photo.dart';

class ObservationPhotoRow extends StatelessWidget {
  const ObservationPhotoRow({
    super.key,
    required this.photo,
    required this.onRemove,
  });

  final ObservationPhoto photo;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Image.file(
                File(photo.localPath),
                fit: BoxFit.cover,
                cacheWidth: 200,
                errorBuilder: (_, __, ___) =>
                const PhotoPlaceholder(compact: true),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Observation photo', style: AppTextStyles.label),
                Text(
                  photo.status == PhotoBackupStatus.onPhone
                      ? 'Saved on phone'
                      : photo.status.label,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove photo',
            onPressed: onRemove,
            icon: const Icon(Icons.close, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}