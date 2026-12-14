import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../data/model/batch.dart';
import '../../data/reoistory/batch_repo.dart';
import 'batch_state.dart';
import 'batches_event.dart';



class BatchesBloc extends Bloc<BatchesEvent, BatchesState> {
  BatchesBloc(this._repo) : super(const BatchesState()) {
    on<BatchesStarted>(_onStarted, transformer: restartable());
    on<BatchesSearchChanged>(_onSearchChanged);
    on<BatchesFilterChanged>(_onFilterChanged);
  }

  final BatchRepo _repo;

  Future<void> _onStarted(
      BatchesStarted event,
      Emitter<BatchesState> emit,
      ) async {
    emit(state.copyWith(status: BatchesStatus.loading));
    try {
      await emit.forEach<List<Batch>>(
        _repo.watchBatches(),
        onData: (batches) =>
            state.copyWith(status: BatchesStatus.loaded, batches: batches),
        onError: (e, _) => state.copyWith(
          status: BatchesStatus.failure,
          message: ErrorMapper.map(e).message,
        ),
      );
    } on Failure catch (f) {
      emit(state.copyWith(status: BatchesStatus.failure, message: f.message));
    }
  }

  void _onSearchChanged(
      BatchesSearchChanged event,
      Emitter<BatchesState> emit,
      ) {
    emit(state.copyWith(query: event.query));
  }

  void _onFilterChanged(
      BatchesFilterChanged event,
      Emitter<BatchesState> emit,
      ) {
    emit(state.copyWith(filter: event.filter));
  }
}