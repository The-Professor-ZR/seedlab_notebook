import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/model/observation.dart';

class ObservationTile extends StatelessWidget {
  const ObservationTile({
    super.key,
    required this.observation,
    required this.dayNumber,
    required this.onTap,
    this.onDelete,
    this.canEdit = true,
  });

  final Observation observation;
  final int dayNumber;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      '${observation.newGerminated} germinated',
      if (observation.failed > 0) '${observation.failed} failed',
    ];

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: canEdit ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text('Day', style: AppTextStyles.caption),
                    Text(
                      '$dayNumber',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(parts.join(' · '), style: AppTextStyles.label),
                    const SizedBox(height: 2),
                    Text(
                      AppDateUtils.format(observation.date),
                      style: AppTextStyles.caption,
                    ),
                    if (observation.note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        observation.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMuted,
                      ),
                    ],
                    if (observation.hasPhotos) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.photo_camera_outlined,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            observation.photos.length == 1
                                ? '1 photo'
                                : '${observation.photos.length} photos',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (canEdit && onDelete != null)
                IconButton(
                  tooltip: 'Delete observation',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}