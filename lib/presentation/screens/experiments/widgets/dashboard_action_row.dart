import 'package:flutter/material.dart';

class DashboardActionsRow extends StatelessWidget {
  const DashboardActionsRow({
    super.key,
    required this.onPhotos,
    required this.onReport,
    this.onComplete,
    this.onReopen,
  });

  final VoidCallback onPhotos;
  final VoidCallback onReport;
  final VoidCallback? onComplete;
  final VoidCallback? onReopen;

  Widget _button(IconData icon, String label, VoidCallback onPressed) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[
      _button(Icons.photo_library_outlined, 'Photos', onPhotos),
      _button(Icons.picture_as_pdf_outlined, 'Report', onReport),
      if (onComplete != null)
        _button(Icons.check_circle_outline, 'Complete', onComplete!),
      if (onReopen != null)
        _button(Icons.lock_open_outlined, 'Reopen', onReopen!),
    ];
    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          buttons[i],
        ],
      ],
    );
  }
}