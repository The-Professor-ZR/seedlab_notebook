import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/calculations/germination_calculator.dart';
import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../data/model/experiment.dart';
import '../../data/model/observation.dart';
import '../../data/reoistory/experiment_repo.dart';
import '../../data/reoistory/observation_repo.dart';

part 'experiment_dashboard_event.dart';
part 'experiment_dashboard_state.dart';

class ExperimentDashboardBloc
    extends Bloc<ExperimentDashboardEvent, ExperimentDashboardState> {
  ExperimentDashboardBloc({
    required ExperimentRepo experimentRepo,
    required ObservationRepo observationRepo,
  })  : _experiments = experimentRepo,
        _observations = observationRepo,
        super(const ExperimentDashboardState()) {
    on<DashboardStarted>(_onStarted, transformer: restartable());
    on<ExperimentCompletePressed>(_onComplete, transformer: droppable());
    on<ExperimentCancelPressed>(_onCancel, transformer: droppable());
    on<ExperimentReopenPressed>(_onReopen, transformer: droppable());
    on<ExperimentDeletePressed>(_onDelete, transformer: droppable());
    on<ObservationDeletePressed>(_onDeleteObservation, transformer: droppable());
  }

  final ExperimentRepo _experiments;
  final ObservationRepo _observations;

  Future<void> _onStarted(
      DashboardStarted event,
      Emitter<ExperimentDashboardState> emit,
      ) async {
    emit(const ExperimentDashboardState());
    try {
      await Future.wait([
        emit.forEach<Experiment?>(
          _experiments.watchOne(event.experimentId),
          onData: (experiment) {
            if (experiment == null) {
              return state.copyWith(status: ExperimentDashboardStatus.gone);
            }
            return _compose(state.copyWith(experiment: experiment));
          },
          onError: (e, _) => state.copyWith(
            status: ExperimentDashboardStatus.failure,
            message: ErrorMapper.map(e).message,
          ),
        ),
        emit.forEach<List<Observation>>(
          _observations.watchObservations(event.experimentId),
          onData: (list) => _compose(
            state.copyWith(observations: list, observationsReady: true),
          ),
           onError: (e, _) => state.copyWith(
            status: ExperimentDashboardStatus.failure,
            message: ErrorMapper.map(e).message,
          ),
        ),
      ]);
    } on Failure catch (f) {
      emit(state.copyWith(
        status: ExperimentDashboardStatus.failure,
        message: f.message,
      ));
    }
  }

  ExperimentDashboardState _compose(ExperimentDashboardState s) {
    if (s.status == ExperimentDashboardStatus.gone) return s;
    final experiment = s.experiment;
    if (experiment == null || !s.observationsReady) return s;

    final counts = s.observations
        .map((o) => ObservationCount(
      dayNumber:
      GerminationCalculator.dayNumber(experiment.startDate, o.date),
      newGerminated: o.newGerminated,
      failed: o.failed,
    ))
        .toList();

    return s.copyWith(
      status: ExperimentDashboardStatus.loaded,
      result: GerminationCalculator.calculate(
        sampleSize: experiment.sampleSize,
        observations: counts,
      ),
      points: GerminationCalculator.runningTotals(counts),
    );
  }

  Future<void> _run(
      Emitter<ExperimentDashboardState> emit,
      Future<void> Function() action,
      String successMessage,
      ) async {
    emit(state.copyWith(isBusy: true));
    try {
      await action();
      emit(state.copyWith(
        isBusy: false,
        message: successMessage,
        messageTick: state.messageTick + 1,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        isBusy: false,
        message: f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  Future<void> _onComplete(
      ExperimentCompletePressed event,
      Emitter<ExperimentDashboardState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    await _run(
      emit,
          () => _experiments.complete(experiment.id),
      'Experiment completed',
    );
  }

  Future<void> _onCancel(
      ExperimentCancelPressed event,
      Emitter<ExperimentDashboardState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    await _run(
      emit,
          () => _experiments.cancel(experiment.id),
      'Experiment cancelled',
    );
  }

  Future<void> _onReopen(
      ExperimentReopenPressed event,
      Emitter<ExperimentDashboardState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    await _run(
      emit,
          () => _experiments.reopen(experiment.id),
      'Experiment reopened',
    );
  }

  Future<void> _onDelete(
      ExperimentDeletePressed event,
      Emitter<ExperimentDashboardState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    emit(state.copyWith(isBusy: true));
    try {
      await _experiments.delete(experiment.id);
      emit(state.copyWith(
        status: ExperimentDashboardStatus.gone,
        isBusy: false,
        deleted: true,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        isBusy: false,
        message: f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  Future<void> _onDeleteObservation(
      ObservationDeletePressed event,
      Emitter<ExperimentDashboardState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;
    await _run(
      emit,
          () => _observations.delete(
        experimentId: experiment.id,
        date: event.date,
      ),
      'Observation deleted',
    );
  }
}