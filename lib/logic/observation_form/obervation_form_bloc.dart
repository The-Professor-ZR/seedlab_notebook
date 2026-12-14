
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;

import '../../core/calculations/germination_calculator.dart';
import '../../core/constants/enums.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/date_utils.dart';
import '../../core/validators/observation validator.dart';
import '../../data/model/experiment.dart';
import '../../data/model/observation.dart';
import '../../data/model/observation_photo.dart';
import '../../data/reoistory/experiment_repo.dart';
import '../../data/reoistory/observation_repo.dart';
import '../../data/reoistory/photo_repo.dart';
import 'obervation_form_event.dart';
import 'obervation_form_state.dart';

class ObservationFormBloc
    extends Bloc<ObservationFormEvent, ObservationFormState> {
  ObservationFormBloc({
    required ObservationRepo observationRepo,
    required ExperimentRepo experimentRepo,
    required PhotoRepo photoRepo,
  })  : _observations = observationRepo,
        _experiments = experimentRepo,
        _photos = photoRepo,
        super(const ObservationFormState()) {
    on<ObservationFormStarted>(_onStarted, transformer: restartable());
    on<ObservationDateChanged>(_onDateChanged);
    on<ObservationGerminatedChanged>(_onGerminatedChanged);
    on<ObservationFailedChanged>(_onFailedChanged);
    on<ObservationNoteChanged>(_onNoteChanged);
    on<ObservationPhotoRequested>(_onPhotoRequested, transformer: droppable());
    on<ObservationPhotoRemoved>(_onPhotoRemoved);
    on<ObservationSubmitted>(_onSubmitted, transformer: droppable());
  }

  final ObservationRepo _observations;
  final ExperimentRepo _experiments;
  final PhotoRepo _photos;

  Future<void> _onStarted(
      ObservationFormStarted event,
      Emitter<ObservationFormState> emit,
      ) async {
    emit(const ObservationFormState());
    try {
      final experiment = await _experiments.getExperiment(event.experimentId);
      if (experiment == null) {
        throw const NotFoundFailure('Experiment not found');
      }
      if (experiment.status != ExperimentStatus.running) {
        throw const RuleFailure('Reopen the experiment to change observations');
      }

      final observations =
      await _observations.getObservations(event.experimentId);

      Observation? original;
      if (event.observationDate != null) {
        original = observations
            .where(
                (o) => AppDateUtils.isSameDay(o.date, event.observationDate!))
            .firstOrNull;
        if (original == null) {
          throw const NotFoundFailure('Observation not found');
        }
      }

      final initial = ObservationFormState(
        status: ObservationFormStatus.ready,
        experiment: experiment,
        observations: observations,
        originalDate: original?.date,
        date: original?.date ?? AppDateUtils.today(),
        newGerminatedText: original == null || original.newGerminated == 0
            ? ''
            : original.newGerminated.toString(),
        failedText: original == null || original.failed == 0
            ? ''
            : original.failed.toString(),
        note: original?.note ?? '',
        photos: original?.photos ?? const [],
      );
      emit(_derive(initial));
    } on Failure catch (f) {
      emit(ObservationFormState(
        status: ObservationFormStatus.loadFailed,
        message: f.message,
      ));
    }
  }

  void _onDateChanged(
      ObservationDateChanged event,
      Emitter<ObservationFormState> emit,
      ) {
    emit(_derive(state.copyWith(date: event.date, isDirty: true)));
  }

  void _onGerminatedChanged(
      ObservationGerminatedChanged event,
      Emitter<ObservationFormState> emit,
      ) {
    emit(_derive(
      state.copyWith(newGerminatedText: event.value, isDirty: true),
    ));
  }

  void _onFailedChanged(
      ObservationFailedChanged event,
      Emitter<ObservationFormState> emit,
      ) {
    emit(_derive(state.copyWith(failedText: event.value, isDirty: true)));
  }

  void _onNoteChanged(
      ObservationNoteChanged event,
      Emitter<ObservationFormState> emit,
      ) {
    emit(_derive(state.copyWith(note: event.value, isDirty: true)));
  }

  Future<void> _onPhotoRequested(
      ObservationPhotoRequested event,
      Emitter<ObservationFormState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    try {
      final photo = await _photos.addPhoto(
        source: event.source,
        experimentId: experiment.id,
      );
      if (photo == null) return;
      emit(state.copyWith(
        photos: [...state.photos, photo],
        addedPhotoIds: {...state.addedPhotoIds, photo.id},
        isDirty: true,
      ));
    } on DevicePermissionFailure {
      emit(state.copyWith(permissionTick: state.permissionTick + 1));
    } on Failure catch (f) {
      emit(state.copyWith(
        message: f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  Future<void> _onPhotoRemoved(
      ObservationPhotoRemoved event,
      Emitter<ObservationFormState> emit,
      ) async {
    final target = state.photos.where((p) => p.id == event.photoId).firstOrNull;
    if (target == null) return;

    final remaining = state.photos.where((p) => p.id != event.photoId).toList();
    final added = {...state.addedPhotoIds};
    if (added.remove(event.photoId)) {
      try {
        await _photos.discardUnsaved(target);
      } catch (_) {}
    }
    emit(state.copyWith(
      photos: remaining,
      addedPhotoIds: added,
      isDirty: true,
    ));
  }

  Future<void> _onSubmitted(
      ObservationSubmitted event,
      Emitter<ObservationFormState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null || state.status != ObservationFormStatus.ready) {
      return;
    }

    final checked = _derive(state, submit: true);
    if (checked.errors.hasAny) {
      emit(checked);
      return;
    }

    emit(checked.copyWith(status: ObservationFormStatus.saving));
    try {
      await _observations.save(
        experimentId: experiment.id,
        date: checked.date,
        newGerminated: checked.newGerminated,
        failed: checked.failed,
        note: checked.note,
        photos: checked.photos,
        originalDate: checked.originalDate,
      );
      emit(checked.copyWith(
        status: ObservationFormStatus.saved,
        addedPhotoIds: const {},
      ));
    } on Failure catch (f) {
      emit(checked.copyWith(
        status: ObservationFormStatus.ready,
        message: f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  ObservationFormState _derive(ObservationFormState s, {bool submit = false}) {
    final experiment = s.experiment;
    if (experiment == null) return s;

    final others = s.observations.where((o) {
      final original = s.originalDate;
      return original == null || !AppDateUtils.isSameDay(o.date, original);
    }).toList();

    final counts = others
        .map((o) => ObservationCount(
      dayNumber:
      GerminationCalculator.dayNumber(experiment.startDate, o.date),
      newGerminated: o.newGerminated,
      failed: o.failed,
    ))
        .toList();

    final before = GerminationCalculator.seedsLeft(
      sampleSize: experiment.sampleSize,
      totalGerminated: GerminationCalculator.totalGerminated(counts),
      totalFailed: GerminationCalculator.totalFailed(counts),
    );

    final germinatedError = ObservationValidators.count(s.newGerminatedText);
    final failedError = ObservationValidators.count(s.failedText);
    final dateError = ObservationValidators.date(
      s.date,
      startDate: experiment.startDate,
      existingDates: s.observations.map((o) => o.date).toSet(),
      editingDate: s.originalDate,
    );

    String? totalsError;
    if (germinatedError == null && failedError == null) {
      totalsError = ObservationValidators.totals(
        newGerminated: s.newGerminated,
        failed: s.failed,
        seedsLeftBefore: before,
      );
    }

    String? entryError;
    if (submit &&
        germinatedError == null &&
        failedError == null &&
        totalsError == null) {
      entryError = ObservationValidators.atLeastOneEntry(
        newGerminated: s.newGerminated,
        failed: s.failed,
        hasNote: s.note.trim().isNotEmpty,
        hasPhoto: s.photos.isNotEmpty,
      );
    }

    final day = GerminationCalculator.dayNumber(experiment.startDate, s.date);
    final after = before - s.newGerminated - s.failed;

    return s.copyWith(
      dayNumber: day < 0 ? 0 : day,
      seedsLeftBefore: before,
      seedsLeftAfter: after < 0 ? 0 : after,
      errors: ObservationErrors(
        date: dateError,
        germinated: germinatedError,
        failed: failedError,
        totals: totalsError,
        entry: entryError,
      ),
    );
  }

  @override
  Future<void> close() async {
    if (state.status != ObservationFormStatus.saved) {
      for (final photo
      in state.photos.where((p) => state.addedPhotoIds.contains(p.id))) {
        try {
          await _photos.discardUnsaved(photo);
        } catch (_) {}
      }
    }
    return super.close();
  }
}







