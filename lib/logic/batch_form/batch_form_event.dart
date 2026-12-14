part of 'batch_form_bloc.dart';

sealed class BatchFormEvent {
  const BatchFormEvent();
}

final class BatchFormStarted extends BatchFormEvent {
  const BatchFormStarted({this.batchId});

  final String? batchId;
}

final class BatchPlantSelected extends BatchFormEvent {
  const BatchPlantSelected(this.species);

  final Species species;
}

final class BatchFieldChanged extends BatchFormEvent {
  const BatchFieldChanged({
    this.variety,
    this.source,
    this.acquiredType,
    this.acquiredDate,
    this.storage,
    this.storageNotes,
    this.quantityText,
  });

  final String? variety;
  final String? source;
  final AcquiredType? acquiredType;
  final DateTime? acquiredDate;
  final StorageCondition? storage;
  final String? storageNotes;
  final String? quantityText;
}

final class BatchFormSubmitted extends BatchFormEvent {
  const BatchFormSubmitted();
}