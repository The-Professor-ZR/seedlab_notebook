import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/photo/widgets/photo_not_found_view.dart';
import 'package:seedlab_notebook/presentation/screens/photo/widgets/viewer_actions.dart';

import '../../../data/reoistory/experiment_repo.dart';
import '../../../data/reoistory/observation_repo.dart';
import '../../../data/reoistory/photo_repo.dart';
import '../../../logic/photo_backup/photo_backup_bloc.dart';
import '../../../logic/photo_backup/photo_backup_event.dart';
import '../../../logic/photo_timeline/photo_timeline_bloc.dart';
import '../../../logic/photo_timeline/photo_timeline_event.dart';
import '../../../logic/photo_timeline/photo_timeline_state.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/photo/photo_placeholder.dart';

class PhotoViewerScreen extends StatelessWidget {
  const PhotoViewerScreen({
    super.key,
    required this.experimentId,
    required this.photoId,
  });

  final String experimentId;
  final String photoId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PhotoTimelineBloc(
        observationRepo: context.read<ObservationRepo>(),
        experimentRepo: context.read<ExperimentRepo>(),
        photoRepo: context.read<PhotoRepo>(),
      )..add(TimelineStarted(experimentId)),
      child: _ViewerView(experimentId: experimentId, photoId: photoId),
    );
  }
}

class _ViewerView extends StatelessWidget {
  const _ViewerView({required this.experimentId, required this.photoId});

  final String experimentId;
  final String photoId;

  Future<void> _delete(BuildContext context, String observationId) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete photo?',
      message: 'This photo will be removed from this phone.',
      confirmLabel: 'Delete photo',
      destructive: true,
    );
    if (ok && context.mounted) {
      context.read<PhotoTimelineBloc>().add(
        TimelinePhotoDeleted(
          observationId: observationId,
          photoId: photoId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PhotoTimelineBloc, PhotoTimelineState>(
          listenWhen: (a, b) => a.deletedTick != b.deletedTick,
          listener: (context, state) {
            if (context.canPop()) context.pop();
          },
        ),
        BlocListener<PhotoTimelineBloc, PhotoTimelineState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick &&
              b.message != null &&
              a.deletedTick == b.deletedTick,
          listener: (context, state) =>
              AppSnackbar.show(context, state.message!, isError: true),
        ),
      ],
      child: BlocBuilder<PhotoTimelineBloc, PhotoTimelineState>(
        builder: (context, state) {
          final found = state.find(photoId);

          Widget body;
          if (state.status == PhotoTimelineStatus.loading) {
            body = const Center(child: CircularProgressIndicator());
          } else if (state.status == PhotoTimelineStatus.failure) {
            body = ErrorView(
              message: state.message ?? 'Could not load the photo',
              onRetry: () => context
                  .read<PhotoTimelineBloc>()
                  .add(TimelineStarted(experimentId)),
            );
          } else if (found == null) {
            body = const Padding(
              padding: EdgeInsets.all(16),
              child: PhotoNotFoundView(),
            );
          } else {
            final photo = found.photo;
            final missing = state.missingPhotoIds.contains(photo.id);
            body = Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: missing
                        ? const PhotoNotFoundView()
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox.expand(
                        child: Image.file(
                          File(photo.localPath),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                          const PhotoPlaceholder(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ViewerActions(
                    status: photo.status,
                    canEdit: state.canEdit,
                    onRetry: () => context.read<PhotoBackupBloc>().add(
                      BackupRetryPressed(
                        experimentId: experimentId,
                        observationId: found.group.observationId,
                        photoId: photo.id,
                      ),
                    ),
                    onDelete: () =>
                        _delete(context, found.group.observationId),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(title: const Text('Photo')),
            body: body,
          );
        },
      ),
    );
  }
}