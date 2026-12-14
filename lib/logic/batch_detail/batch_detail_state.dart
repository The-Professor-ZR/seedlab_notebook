part of 'batch_detail_bloc.dart';

enum BatchDetailStatus { loading, loaded, failure, gone }

class BatchDetailState {
  const BatchDetailState({
    this.status = BatchDetailStatus.loading,
    this.batch,
    this.experiments = const [],
    this.deleted = false,
    this.message,
    this.messageTick = 0,
  });

  final BatchDetailStatus status;
  final Batch? batch;
  final List<Experiment> experiments;
  final bool deleted;
  final String? message;
  final int messageTick;

  bool get canDelete => experiments.isEmpty && (batch?.experimentCount ?? 0) == 0;

  BatchDetailState copyWith({
    BatchDetailStatus? status,
    Batch? batch,
    List<Experiment>? experiments,
    bool? deleted,
    String? message,
    int? messageTick,
  }) {
    return BatchDetailState(
      status: status ?? this.status,
      batch: batch ?? this.batch,
      experiments: experiments ?? this.experiments,
      deleted: deleted ?? this.deleted,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}