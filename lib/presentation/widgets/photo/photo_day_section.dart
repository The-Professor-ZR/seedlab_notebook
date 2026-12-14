import 'package:flutter/material.dart';
import 'package:seedlab_notebook/presentation/widgets/photo/photo_tile.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../data/model/observation_photo.dart';
import '../../../logic/photo_timeline/photo_timeline_state.dart';

class PhotoDaySection extends StatelessWidget {
  const PhotoDaySection({
    super.key,
    required this.group,
    required this.missingPhotoIds,
    required this.onPhotoTap,
  });

  final PhotoDayGroup group;
  final Set<String> missingPhotoIds;
  final ValueChanged<ObservationPhoto> onPhotoTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            'Day ${group.dayNumber} | ${group.newGerminated} germinated',
            style: AppTextStyles.subtitle,
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: group.photos.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final photo = group.photos[index];
            return PhotoTile(
              photo: photo,
              missing: missingPhotoIds.contains(photo.id),
              onTap: () => onPhotoTap(photo),
            );
          },
        ),
      ],
    );
  }
}