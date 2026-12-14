import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../data/model/comparison_result.dart';
import '../../data/model/experiment.dart';
import '../../data/reoistory/comparison_repo.dart';

part 'comparison_event.dart';
part 'comparison_state.dart';

class ComparisonBloc extends Bloc<ComparisonEvent, ComparisonState> {
  ComparisonBloc(this._repo) : super(const ComparisonState()) {
    on<ComparisonStarted>(_onStarted, transformer: restartable());
    on<ComparisonPlantSelected>(_onPlantSelected, transformer: restartable());
    on<ComparisonBatchAdded>(_onBatchAdded);
    on<ComparisonBatchRemoved>(_onBatchRemoved);
  }

  final ComparisonRepo _repo;

  Future<void> _onStarted(
      ComparisonStarted event,
      Emitter<ComparisonState> emit,
      ) async {
    final previous = state.selectedSpecies;
    emit(state.copyWith(status: ComparisonStatus.loading));
    try {
      final species = await _repo.speciesWithCompleted();
      if (emit.isDone) return;
      emit(ComparisonState(
        status: ComparisonStatus.ready,
        speciesOptions: species,
      ));
      if (previous != null && species.contains(previous)) {
        await _loadPlant(previous, emit);
      }
    } on Failure catch (f) {
      emit(state.copyWith(status: ComparisonStatus.failure, message: f.message));
    }
  }

  Future<void> _onPlantSelected(
      ComparisonPlantSelected event,
      Emitter<ComparisonState> emit,
      ) async {
    await _loadPlant(event.species, emit);
  }

  Future<void> _loadPlant(
      String species,
      Emitter<ComparisonState> emit,
      ) async {
    emit(state.copyWith(
      selectedSpecies: species,
      isLoadingPlant: true,
      selected: const [],
      available: const [],
      clearResult: true,
    ));
    try {
      final available = await _repo.completedFor(species);
      if (emit.isDone) return;
      final defaults = _repo.latestPerBatch(available).take(2).toList();
      emit(_withResult(
        state.copyWith(
          isLoadingPlant: false,
          available: available,
          selected: defaults,
        ),
      ));
    } on Failure catch (f) {
      if (emit.isDone) return;
      emit(state.copyWith(
        isLoadingPlant: false,
        message: f.message,
        messageTick: state.messageTick + 1,
      ));
    }
  }

  void _onBatchAdded(
      ComparisonBatchAdded event,
      Emitter<ComparisonState> emit,
      ) {
    final candidate =
        state.available.where((e) => e.id == event.experimentId).firstOrNull;
    if (candidate == null) return;

    final others =
    state.selected.where((e) => e.batchId != candidate.batchId).toList();
    if (others.length >= AppConstants.maxCompareBatches) {
      emit(state.copyWith(
        message: 'You can compare up to ${AppConstants.maxCompareBatches} batches',
        messageTick: state.messageTick + 1,
      ));
      return;
    }
    emit(_withResult(state.copyWith(selected: [...others, candidate])));
  }

  void _onBatchRemoved(
      ComparisonBatchRemoved event,
      Emitter<ComparisonState> emit,
      ) {
    final remaining =
    state.selected.where((e) => e.id != event.experimentId).toList();
    emit(_withResult(state.copyWith(selected: remaining)));
  }

  ComparisonState _withResult(ComparisonState s) {
    final species = s.selectedSpecies;
    if (species == null || s.selected.length < AppConstants.minCompareBatches) {
      return s.copyWith(clearResult: true);
    }
    try {
      final result = _repo.compare(species: species, experiments: s.selected);
      return s.copyWith(result: result);
    } on Failure catch (f) {
      return s.copyWith(
        clearResult: true,
        message: f.message,
        messageTick: s.messageTick + 1,
      );
    }
  }
}