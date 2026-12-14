import 'package:flutter/material.dart';

import '../../../../app/theme/app_text_styles.dart';

class ReportOptions extends StatelessWidget {
  const ReportOptions({
    super.key,
    required this.includePhotos,
    required this.includeChart,
    required this.onPhotosChanged,
    required this.onChartChanged,
  });

  final bool includePhotos;
  final bool includeChart;
  final ValueChanged<bool> onPhotosChanged;
  final ValueChanged<bool> onChartChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          CheckboxListTile(
            value: includePhotos,
            onChanged: (v) => onPhotosChanged(v ?? false),
            title: Text('Include photos', style: AppTextStyles.label),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const Divider(),
          CheckboxListTile(
            value: includeChart,
            onChanged: (v) => onChartChanged(v ?? false),
            title: Text('Include chart', style: AppTextStyles.label),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
    );
  }
}