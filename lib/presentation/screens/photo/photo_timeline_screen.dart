import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/calculations/germination_calculator.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../data/reoistory/observation_repo.dart';
import '../../../data/reoistory/photo_repo.dart';
import '../../../logic/photo_backup/photo_backup_bloc.dart';
import '../../../logic/photo_backup/photo_backup_event.dart';
import '../../../logic/photo_timeline/photo_timeline_bloc.dart';
import '../../../logic/photo_timeline/photo_timeline_event.dart';
import '../../../logic/photo_timeline/photo_timeline_state.dart';
import '../../../service/permission_service.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/experiments/widgets/add_photo_section.dart';
import '../../widgets/photo/back_off_strip.dart';
import '../../widgets/photo/backup_firsttime_dialog.dart';
import '../../widgets/photo/backup_progress_sheet.dart';
import '../../widgets/photo/camera_permission_dialog.dart';
import '../../widgets/photo/photo_day_section.dart';

class PhotoTimelineScreen extends StatelessWidget {
  const PhotoTimelineScreen({super.key, required this.experimentId});

  final String experimentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PhotoTimelineBloc(
        observationRepo: context.read<ObservationRepo>(),
        experimentRepo: context.read<ExperimentRepo>(),
        photoRepo: context.read<PhotoRepo>(),
      )..add(TimelineStarted(experimentId)),
      child: _TimelineView(experimentId: experimentId),
    );
  }
}

class _TimelineView extends StatelessWidget {
  const _TimelineView({required this.experimentId});

  final String experimentId;

  Future<void> _addPhoto(
      BuildContext context,
      PhotoTimelineState state,
      ) async {
    if (state.observationDays.isEmpty) {
      AppSnackbar.show(context, 'Add an observation first', isError: true);
      return;
    }

    String? observationId;
    if (state.observationDays.length == 1) {
      observationId = state.observationDays.first.id;
    } else {
      observationId = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text('Add photo to which day?',
                    style: AppTextStyles.subtitle),
              ),
              for (final day in state.observationDays)
                ListTile(
                  title: Text(AppDateUtils.format(day.date)),
                  subtitle: Text(
                    'Day ${GerminationCalculator.dayNumber(state.experiment!.startDate, day.date)}',
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(day.id),
                ),
            ],
          ),
        ),
      );
    }
    if (observationId == null || !context.mounted) return;

    final source = await showPhotoSourceSheet(context);
    if (source == null || !context.mounted) return;
    context.read<PhotoTimelineBloc>().add(
      TimelinePhotoAdded(observationId: observationId, source: source),
    );
  }

  Future<void> _turnOnBackup(BuildContext context) async {
    final ok = await showBackupFirstTimeDialog(context);
    if (ok && context.mounted) {
      context.read<PhotoBackupBloc>().add(const BackupToggled(true));
    }
  }

  Future<void> _askPermission(BuildContext context) async {
    final open = await showCameraPermissionDialog(context);
    if (open) await PermissionService().openSettings();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PhotoTimelineBloc, PhotoTimelineState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) {
            final added = state.message == 'Photo added';
            AppSnackbar.show(context, state.message!, isError: !added &&
                state.message != AppStrings.photoDeleted);
            if (added) {
              final backup = context.read<PhotoBackupBloc>();
              if (backup.state.enabled) backup.add(const BackupNowPressed());
            }
          },
        ),
        BlocListener<PhotoTimelineBloc, PhotoTimelineState>(
          listenWhen: (a, b) => a.permissionTick != b.permissionTick,
          listener: (context, state) => _askPermission(context),
        ),
      ],
      child: BlocBuilder<PhotoTimelineBloc, PhotoTimelineState>(
        builder: (context, state) {
          final backup = context.watch<PhotoBackupBloc>().state;

          return Scaffold(
            appBar: AppBar(
              title: Text(state.experiment?.displayName ?? 'Photos'),
            ),
            floatingActionButton:
            state.status == PhotoTimelineStatus.loaded && state.canEdit
                ? FloatingActionButton.extended(
              onPressed: () => _addPhoto(context, state),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Add photo'),
            )
                : null,
            body: switch (state.status) {
              PhotoTimelineStatus.loading =>
              const Center(child: CircularProgressIndicator()),
              PhotoTimelineStatus.failure => ErrorView(
                message: state.message ?? 'Could not load photos',
                onRetry: () => context
                    .read<PhotoTimelineBloc>()
                    .add(TimelineStarted(experimentId)),
              ),
              PhotoTimelineStatus.loaded => Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                    children: [
                      if (!backup.enabled)
                        BackupOffStrip(
                          onTurnOn: () => _turnOnBackup(context),
                        ),
                      if (state.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: EmptyState(
                            icon: Icons.photo_library_outlined,
                            title: AppStrings.noPhotos,
                            message: state.canEdit
                                ? 'Tap Add photo to attach one to a '
                                'counting day.'
                                : null,
                          ),
                        ),
                      for (final group in state.groups)
                        PhotoDaySection(
                          group: group,
                          missingPhotoIds: state.missingPhotoIds,
                          onPhotoTap: (photo) => context.push(
                            AppRoutes.photoViewer(experimentId, photo.id),
                          ),
                        ),
                    ],
                  ),
                  if (backup.showProgress)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: BackupProgressSheet(
                        done: backup.done,
                        total: backup.total,
                        onClose: () => context
                            .read<PhotoBackupBloc>()
                            .add(const BackupProgressClosed()),
                      ),
                    ),
                ],
              ),
            },
          );
        },
      ),
    );
  }
}