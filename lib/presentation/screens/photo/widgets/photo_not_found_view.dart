import 'package:flutter/material.dart';

import '../../../widgets/photo/photo_placeholder.dart';

class PhotoNotFoundView extends StatelessWidget {
  const PhotoNotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: const SizedBox.expand(child: PhotoPlaceholder()),
    );
  }
}