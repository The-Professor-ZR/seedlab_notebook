import 'dart:io';

import 'package:flutter/material.dart';
import 'package:seedlab_notebook/presentation/widgets/photo/photo_placeholder.dart';
import 'package:seedlab_notebook/presentation/widgets/photo/photo_status_badge.dart';

import '../../../data/model/observation_photo.dart';

class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.photo,
    required this.onTap,
    this.missing = false,
  });

  final ObservationPhoto photo;
  final VoidCallback onTap;
  final bool missing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Photo, ${photo.status.label}',
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (missing)
                const PhotoPlaceholder(compact: true)
              else
                Image.file(
                  File(photo.localPath),
                  fit: BoxFit.cover,
                  cacheWidth: 400,
                  errorBuilder: (_, __, ___) =>
                  const PhotoPlaceholder(compact: true),
                ),
              Positioned(
                left: 6,
                right: 6,
                bottom: 6,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: PhotoStatusBadge(status: photo.status),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}