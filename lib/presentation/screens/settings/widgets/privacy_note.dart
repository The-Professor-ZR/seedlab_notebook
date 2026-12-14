import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';

class PrivacyNote extends StatelessWidget {
  const PrivacyNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        'Your batches, experiments, observations, notes, photos and profile '
            'are private. SeedLab works offline and updates online when internet '
            'comes back.',
        style: AppTextStyles.caption,
      ),
    );
  }
}