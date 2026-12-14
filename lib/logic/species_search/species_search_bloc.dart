import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seedlab_notebook/logic/species_search/species_search_state.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/validators/batch_validator.dart';
import '../../data/model/species.dart';
import '../../data/reoistory/species_repo.dart';

part 'species_search_event.dart';


class SpeciesSearchBloc extends Bloc<SpeciesSearchEvent, SpeciesSearchState> {
  SpeciesSearchBloc(this._repo) : super(const SpeciesSearchState()) {
    on<SpeciesQueryChanged>(_onQueryChanged, transformer: restartable());
    on<SpeciesRetryPressed>(_onRetry, transformer: restartable());
    on<SpeciesManualNameEntered>(_onManualName, transformer: droppable());
  }

  final SpeciesRepo _repo;

  Future<void> _onQueryChanged(
      SpeciesQueryChanged event,
      Emitter<SpeciesSearchState> emit,
      ) async {
    _repo.cancelPending();
    final query = event.query.trim();

    if (query.length < AppConstants.speciesMinChars) {
      emit(SpeciesSearchState(query: event.query));
      return;
    }

    emit(state.copyWith(query: event.query));
    await Future<void>.delayed(AppConstants.searchDebounce);
    if (emit.isDone) return;
    await _search(query, emit);
  }

  Future<void> _onRetry(
      SpeciesRetryPressed event,
      Emitter<SpeciesSearchState> emit,
      ) async {
    final query = state.query.trim();
    if (query.length < AppConstants.speciesMinChars) return;
    await _search(query, emit);
  }

  Future<void> _search(
      String query,
      Emitter<SpeciesSearchState> emit,
      ) async {
    emit(state.copyWith(status: SpeciesSearchStatus.loading));
    try {
      final result = await _repo.search(query);
      if (emit.isDone) return;
      emit(state.copyWith(
        status: result.isEmpty
            ? SpeciesSearchStatus.empty
            : SpeciesSearchStatus.results,
        results: result.species,
        fromCache: result.fromCache,
      ));
    } on Failure catch (f) {
      if (emit.isDone) return;
      emit(state.copyWith(
        status: SpeciesSearchStatus.failure,
        results: const [],
        message: f.message,
      ));
    }
  }

  Future<void> _onManualName(
      SpeciesManualNameEntered event,
      Emitter<SpeciesSearchState> emit,
      ) async {
    final name = event.name.trim();
    final error = BatchValidators.species(name);
    if (error != null) {
      emit(state.copyWith(
        message: error,
        messageTick: state.messageTick + 1,
      ));
      return;
    }

    emit(state.copyWith(status: SpeciesSearchStatus.verifying));
    Species? match;
    try {
      match = await _repo
          .verifyTypedName(name)
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      match = null;
    }
    emit(state.copyWith(
      status: SpeciesSearchStatus.selected,
      selected: match ?? Species.manual(name),
    ));
  }
}