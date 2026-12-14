import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;

import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../data/model/observation_photo.dart';
import '../../photo/observation_photo_row.dart';

Future<ImageSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Take a photo'),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
}

class AddPhotoSection extends StatelessWidget {
  const AddPhotoSection({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ObservationPhoto> photos;
  final ValueChanged<ImageSource> onAdd;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              final source = await showPhotoSourceSheet(context);
              if (source != null) onAdd(source);
            },
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Add photo'),
          ),
        ),
        const SizedBox(height: 6),
        Text(AppStrings.photographSeedsOnly, style: AppTextStyles.caption),
        for (final photo in photos)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ObservationPhotoRow(
              photo: photo,
              onRemove: () => onRemove(photo.id),
            ),
          ),
      ],
    );
  }
}