import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../data/model/batch.dart';
import '../../data/model/experiment.dart';
import '../../data/reoistory/batch_repo.dart';
import '../../data/reoistory/experiment_repo.dart';

part 'batch_detail_event.dart';
part 'batch_detail_state.dart';

class BatchDetailBloc extends Bloc<BatchDetailEvent, BatchDetailState> {
  BatchDetailBloc({
    required BatchRepo batchRepo,
    required ExperimentRepo experimentRepo,
  })  : _batches = batchRepo,
        _experiments = experimentRepo,
        super(const BatchDetailState()) {
    on<BatchDetailStarted>(_onStarted, transformer: restartable());
    on<BatchHidePressed>(_onHide, transformer: droppable());
    on<BatchDeletePressed>(_onDelete, transformer: droppable());
  }

  final BatchRepo _batches;
  final ExperimentRepo _experiments;

  Future<void> _onStarted(
      BatchDetailStarted event,
      Emitter<BatchDetailState> emit,
      ) async {
    emit(const BatchDetailState());
    try {
      await Future.wait([
        emit.forEach<Batch?>(
          _batches.watchBatch(event.batchId),
          onData: (batch) {
            if (batch == null) {
              return state.copyWith(status: BatchDetailStatus.gone);
            }
            if (state.status == BatchDetailStatus.gone) return state;
            return state.copyWith(
              status: BatchDetailStatus.loaded,
              batch: batch,
            );
          },
          onError: (e, _) => state.copyWith(
            status: BatchDetailStatus.failure,
            message: ErrorMapper.map(e).message,
          ),
        ),
        emit.forEach<List<Experiment>>(
          _experiments.watchForBatch(event.batchId),
          onData: (list) => state.copyWith(experiments: list),
          onError: (_, __) => state,
        ),
      ]);
    } on Failure catch (f) {
      emit(state.copyWith(status: BatchDetailStatus.failure, message: f.message));
    }
  }

  Future<void> _onHide(
      BatchHidePressed event,
      Emitter<BatchDetailState> emit,
      ) async {
    final batch = state.batch;
    if (batch == null) return;
    try {
      await _batches.setArchived(batch.id, !batch.archived);
      emit(state.copyWith(
        message: batch.archived ? 'Batch restored' : 'Batch hidden',
        messageTick: state.messageTick + 1,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(message: f.message, messageTick: state.messageTick + 1));
    }
  }

  Future<void> _onDelete(
      BatchDeletePressed event,
      Emitter<BatchDetailState> emit,
      ) async {
    final batch = state.batch;
    if (batch == null) return;
    try {
      await _batches.delete(batch.id);
      emit(state.copyWith(status: BatchDetailStatus.gone, deleted: true));
    } on Failure catch (f) {
      emit(state.copyWith(message: f.message, messageTick: state.messageTick + 1));
    }
  }
}