part of 'batch_detail_bloc.dart';

sealed class BatchDetailEvent {
  const BatchDetailEvent();
}

final class BatchDetailStarted extends BatchDetailEvent {
  const BatchDetailStarted(this.batchId);

  final String batchId;
}

final class BatchHidePressed extends BatchDetailEvent {
  const BatchHidePressed();
}

final class BatchDeletePressed extends BatchDetailEvent {
  const BatchDeletePressed();
}