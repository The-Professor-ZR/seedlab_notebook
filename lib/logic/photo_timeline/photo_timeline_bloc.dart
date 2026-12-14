import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:seedlab_notebook/logic/photo_timeline/photo_timeline_event.dart';
import 'package:seedlab_notebook/logic/photo_timeline/photo_timeline_state.dart';

import '../../core/calculations/germination_calculator.dart';
import '../../core/constants/strings.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../data/model/observation.dart';
import '../../data/reoistory/experiment_repo.dart';
import '../../data/reoistory/observation_repo.dart';
import '../../data/reoistory/photo_repo.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

class PhotoTimelineBloc extends Bloc<PhotoTimelineEvent, PhotoTimelineState> {
  PhotoTimelineBloc({
    required ObservationRepo observationRepo,
    required  experimentRepo,
    required PhotoRepo photoRepo,
  })  : _observations = observationRepo,
        _experiments = experimentRepo,
        _photos = photoRepo,
        super(const PhotoTimelineState()) {
    on<TimelineStarted>(_onStarted, transformer: restartable());
    on<TimelinePhotoAdded>(_onPhotoAdded, transformer: droppable());
    on<TimelinePhotoDeleted>(_onPhotoDeleted, transformer: droppable());
  }

  final ObservationRepo _observations;
  final ExperimentRepo _experiments;
  final PhotoRepo _photos;

  Future<void> _onStarted(
      TimelineStarted event,
      Emitter<PhotoTimelineState> emit,
      ) async {
    emit(const PhotoTimelineState());
    try {
      final experiment = await _experiments.getExperiment(event.experimentId);
      if (experiment == null) throw const NotFoundFailure('Experiment not found');
      emit(state.copyWith(experiment: experiment));

      await emit.onEach<List<Observation>>(
        _observations.watchObservations(event.experimentId),
        onData: (observations) async {
          final groups = <PhotoDayGroup>[];
          final missing = <String>{};
          for (final o in observations) {
            if (o.photos.isEmpty) continue;
            for (final p in o.photos) {
              if (!await _photos.fileExists(p.localPath)) missing.add(p.id);
            }
            groups.add(PhotoDayGroup(
              observationId: o.id,
              date: o.date,
              dayNumber:
              GerminationCalculator.dayNumber(experiment.startDate, o.date),
              newGerminated: o.newGerminated,
              photos: o.photos,
            ));
          }
          if (emit.isDone) return;
          emit(state.copyWith(
            status: PhotoTimelineStatus.loaded,
            groups: groups,
            observationDays: observations
                .map((o) => (id: o.id, date: o.date))
                .toList(),
            missingPhotoIds: missing,
          ));
        },
        onError: (e, _) => emit(state.copyWith(
          status: PhotoTimelineStatus.failure,
          message: ErrorMapper.map(e).message,
        )),
      );
    } on Failure catch (f) {
      emit(state.copyWith(status: PhotoTimelineStatus.failure, message: f.message));
    }
  }

  Future<void> _onPhotoAdded(
      TimelinePhotoAdded event,
      Emitter<PhotoTimelineState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    try {
      final photo = await _photos.addPhoto(
        source: event.source,
        experimentId: experiment.id,
      );
      if (photo == null) return;
      try {
        await _photos.attachPhoto(
          experimentId: experiment.id,
          observationId: event.observationId,
          photo: photo,
        );
      } catch (_) {
        await _photos.discardUnsaved(photo);
        rethrow;
      }
      emit(state.copyWith(
        message: 'Photo added',
        messageTick: state.messageTick + 1,
      ));
    } on DevicePermissionFailure {
      emit(state.copyWith(permissionTick: state.permissionTick + 1));
    } on Failure catch (f) {
      emit(state.copyWith(message: f.message, messageTick: state.messageTick + 1));
    }
  }

  Future<void> _onPhotoDeleted(
      TimelinePhotoDeleted event,
      Emitter<PhotoTimelineState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    try {
      await _photos.deletePhoto(
        experimentId: experiment.id,
        observationId: event.observationId,
        photoId: event.photoId,
      );
      emit(state.copyWith(
        message: AppStrings.photoDeleted,
        messageTick: state.messageTick + 1,
        deletedTick: state.deletedTick + 1,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(message: f.message, messageTick: state.messageTick + 1));
    }
  }
}

