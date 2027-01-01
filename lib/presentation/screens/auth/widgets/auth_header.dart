import 'package:flutter/material.dart';
import '../../../../app/theme/app_text_styles.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                cacheWidth: 132,
                semanticLabel: 'SeedLab Notebook logo',
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SeedLab', style: AppTextStyles.title),
                Text('Notebook', style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(tagline, style: AppTextStyles.bodyMuted),
      ],
    );
  }
}