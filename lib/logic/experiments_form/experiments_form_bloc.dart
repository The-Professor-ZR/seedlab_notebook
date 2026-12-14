import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/constants/strings.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/date_utils.dart';
import '../../core/validators/experiments_validator.dart';
import '../../data/reoistory/batch_repo.dart';
import '../../data/reoistory/experiment_repo.dart';
import 'experiments_form_event.dart';
import 'experiments_form_state.dart';


class ExperimentFormBloc
    extends Bloc<ExperimentFormEvent, ExperimentFormState> {
  ExperimentFormBloc({
    required ExperimentRepo experimentRepo,
    required BatchRepo batchRepo,
  })  : _experiments = experimentRepo,
        _batches = batchRepo,
        super(const ExperimentFormState()) {
    on<ExperimentFormStarted>(_onStarted, transformer: restartable());
    on<ExperimentFieldChanged>(_onFieldChanged);
    on<ExperimentStartPressed>(_onStart, transformer: droppable());
  }

  final ExperimentRepo _experiments;
  final BatchRepo _batches;

  Future<void> _onStarted(
      ExperimentFormStarted event,
      Emitter<ExperimentFormState> emit,
      ) async {
    emit(const ExperimentFormState());
    try {
      final batch = await _batches.getBatch(event.batchId);
      if (batch == null) throw const NotFoundFailure('Batch not found');
      emit(ExperimentFormState(
        status: ExperimentFormStatus.ready,
        batch: batch,
        startDate: AppDateUtils.today(),
      ));
    } on Failure catch (f) {
      emit(ExperimentFormState(
        status: ExperimentFormStatus.loadFailed,
        message: f.message,
      ));
    }
  }

  void _onFieldChanged(
      ExperimentFieldChanged event,
      Emitter<ExperimentFormState> emit,
      ) {
    emit(_validate(state.copyWith(
      sampleSizeText: event.sampleSizeText,
      medium: event.medium,
      temperatureText: event.temperatureText,
      startDate: event.startDate,
      notes: event.notes,
      isDirty: true,
    )));
  }

  Future<void> _onStart(
      ExperimentStartPressed event,
      Emitter<ExperimentFormState> emit,
      ) async {
    final batch = state.batch;
    if (batch == null || state.status != ExperimentFormStatus.ready) return;

    final checked = _validate(state.copyWith(submitted: true));
    if (checked.errors.hasAny) {
      emit(checked);
      return;
    }

    emit(checked.copyWith(status: ExperimentFormStatus.saving));
    try {
      final experiment = await _experiments.start(
        batchId: batch.id,
        sampleSize: int.parse(checked.sampleSizeText.trim()),
        medium: checked.medium,
        temperatureC:
        double.parse(checked.temperatureText.trim().replaceAll(',', '.')),
        startDate: checked.startDate,
        notes: checked.notes,
      );
      emit(checked.copyWith(
        status: ExperimentFormStatus.saved,
        experimentId: experiment.id,
      ));
    } on Failure catch (f) {
      emit(checked.copyWith(
        status: ExperimentFormStatus.ready,
        message: f.message,
        messageTick: checked.messageTick + 1,
      ));
    }
  }

  ExperimentFormState _validate(ExperimentFormState s) {
    final batch = s.batch;
    if (batch == null) return s;

    final sampleError = s.sampleSizeText.trim().isEmpty
        ? (s.submitted ? AppStrings.sampleSizeRange : null)
        : ExperimentValidators.sampleSize(
      s.sampleSizeText,
      stock: batch.quantityOnHand,
    );

    final temperatureError = s.temperatureText.trim().isEmpty
        ? (s.submitted ? AppStrings.temperatureRange : null)
        : ExperimentValidators.temperature(s.temperatureText);

    final dateError = ExperimentValidators.startDate(
      s.startDate,
      acquiredDate: batch.acquiredDate,
    );

    return s.copyWith(
      errors: ExperimentFormErrors(
        sampleSize: sampleError,
        temperature: temperatureError,
        startDate: dateError,
      ),
    );
  }
}