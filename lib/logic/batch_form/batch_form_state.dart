part of 'batch_form_bloc.dart';

enum BatchFormStatus { loading, ready, saving, saved, loadFailed }

class BatchFormErrors {
  const BatchFormErrors({
    this.species,
    this.date,
    this.storage,
    this.quantity,
    this.variety,
    this.source,
  });

  final String? species;
  final String? date;
  final String? storage;
  final String? quantity;
  final String? variety;
  final String? source;

  bool get hasAny =>
      species != null ||
          date != null ||
          storage != null ||
          quantity != null ||
          variety != null ||
          source != null;
}

class BatchFormState {
  const BatchFormState({
    this.status = BatchFormStatus.loading,
    this.original,
    this.species = '',
    this.speciesKey,
    this.verified = false,
    this.variety = '',
    this.source = '',
    this.acquiredType = AcquiredType.bought,
    this.acquiredDate,
    this.storage,
    this.storageNotes = '',
    this.quantityText = '',
    this.errors = const BatchFormErrors(),
    this.submitted = false,
    this.isDirty = false,
    this.message,
    this.messageTick = 0,
  });

  final BatchFormStatus status;
  final Batch? original;
  final String species;
  final int? speciesKey;
  final bool verified;
  final String variety;
  final String source;
  final AcquiredType acquiredType;
  final DateTime? acquiredDate;
  final StorageCondition? storage;
  final String storageNotes;
  final String quantityText;
  final BatchFormErrors errors;
  final bool submitted;
  final bool isDirty;
  final String? message;
  final int messageTick;

  bool get isEditing => original != null;

  bool get isSaving => status == BatchFormStatus.saving;

  bool get hasSpecies => species.trim().isNotEmpty;

  BatchFormState copyWith({
    BatchFormStatus? status,
    Batch? original,
    String? species,
    int? speciesKey,
    bool clearSpeciesKey = false,
    bool? verified,
    String? variety,
    String? source,
    AcquiredType? acquiredType,
    DateTime? acquiredDate,
    StorageCondition? storage,
    String? storageNotes,
    String? quantityText,
    BatchFormErrors? errors,
    bool? submitted,
    bool? isDirty,
    String? message,
    int? messageTick,
  }) {
    return BatchFormState(
      status: status ?? this.status,
      original: original ?? this.original,
      species: species ?? this.species,
      speciesKey: clearSpeciesKey ? null : (speciesKey ?? this.speciesKey),
      verified: verified ?? this.verified,
      variety: variety ?? this.variety,
      source: source ?? this.source,
      acquiredType: acquiredType ?? this.acquiredType,
      acquiredDate: acquiredDate ?? this.acquiredDate,
      storage: storage ?? this.storage,
      storageNotes: storageNotes ?? this.storageNotes,
      quantityText: quantityText ?? this.quantityText,
      errors: errors ?? this.errors,
      submitted: submitted ?? this.submitted,
      isDirty: isDirty ?? this.isDirty,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}