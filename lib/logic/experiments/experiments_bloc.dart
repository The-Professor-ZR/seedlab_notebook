import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../data/model/experiment.dart';
import '../../data/reoistory/experiment_repo.dart';

part 'experiments_event.dart';
part 'experiments_state.dart';

class ExperimentsBloc extends Bloc<ExperimentsEvent, ExperimentsState> {
  ExperimentsBloc(this._repo) : super(const ExperimentsState()) {
    on<ExperimentsStarted>(_onStarted, transformer: restartable());
    on<ExperimentsStatusFilterChanged>(_onFilterChanged);
    on<ExperimentsSearchChanged>(_onSearchChanged);
  }

  final ExperimentRepo _repo;

  Future<void> _onStarted(
      ExperimentsStarted event,
      Emitter<ExperimentsState> emit,
      ) async {
    emit(state.copyWith(status: ExperimentsStatus.loading));
    try {
      await emit.forEach<List<Experiment>>(
        _repo.watchAll(),
        onData: (list) =>
            state.copyWith(status: ExperimentsStatus.loaded, all: list),
        onError: (e, _) => state.copyWith(
          status: ExperimentsStatus.failure,
          message: ErrorMapper.map(e).message,
        ),
      );
    } on Failure catch (f) {
      emit(state.copyWith(status: ExperimentsStatus.failure, message: f.message));
    }
  }

  void _onFilterChanged(
      ExperimentsStatusFilterChanged event,
      Emitter<ExperimentsState> emit,
      ) {
    emit(state.copyWith(filter: event.filter));
  }

  void _onSearchChanged(
      ExperimentsSearchChanged event,
      Emitter<ExperimentsState> emit,
      ) {
    emit(state.copyWith(query: event.query));
  }
}