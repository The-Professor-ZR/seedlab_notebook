import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/constants/enums.dart';
import '../../core/constants/strings.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/date_utils.dart';
import '../../core/validators/batch_validator.dart';
import '../../data/model/batch.dart';
import '../../data/model/species.dart';
import '../../data/reoistory/batch_repo.dart';

part 'batch_form_event.dart';
part 'batch_form_state.dart';

class BatchFormBloc extends Bloc<BatchFormEvent, BatchFormState> {
  BatchFormBloc(this._repo) : super(const BatchFormState()) {
    on<BatchFormStarted>(_onStarted, transformer: restartable());
    on<BatchPlantSelected>(_onPlantSelected);
    on<BatchFieldChanged>(_onFieldChanged);
    on<BatchFormSubmitted>(_onSubmitted, transformer: droppable());
  }

  final BatchRepo _repo;

  Future<void> _onStarted(
      BatchFormStarted event,
      Emitter<BatchFormState> emit,
      ) async {
    final id = event.batchId;
    if (id == null) {
      emit(BatchFormState(
        status: BatchFormStatus.ready,
        acquiredDate: AppDateUtils.today(),
      ));
      return;
    }

    emit(const BatchFormState());
    try {
      final batch = await _repo.getBatch(id);
      if (batch == null) throw const NotFoundFailure('Batch not found');
      emit(BatchFormState(
        status: BatchFormStatus.ready,
        original: batch,
        species: batch.species,
        speciesKey: batch.speciesKey,
        verified: batch.verified,
        variety: batch.variety,
        source: batch.source,
        acquiredType: batch.acquiredType,
        acquiredDate: batch.acquiredDate,
        storage: batch.storageCondition,
        storageNotes: batch.storageNotes,
        quantityText: batch.quantityOnHand?.toString() ?? '',
      ));
    } on Failure catch (f) {
      emit(BatchFormState(
        status: BatchFormStatus.loadFailed,
        message: f.message,
      ));
    }
  }

  void _onPlantSelected(
      BatchPlantSelected event,
      Emitter<BatchFormState> emit,
      ) {
    final species = event.species;
    emit(_validate(state.copyWith(
      species: species.name,
      speciesKey: species.key,
      clearSpeciesKey: species.key == null,
      verified: species.verified,
      isDirty: true,
    )));
  }

  void _onFieldChanged(
      BatchFieldChanged event,
      Emitter<BatchFormState> emit,
      ) {
    emit(_validate(state.copyWith(
      variety: event.variety,
      source: event.source,
      acquiredType: event.acquiredType,
      acquiredDate: event.acquiredDate,
      storage: event.storage,
      storageNotes: event.storageNotes,
      quantityText: event.quantityText,
      isDirty: true,
    )));
  }

  Future<void> _onSubmitted(
      BatchFormSubmitted event,
      Emitter<BatchFormState> emit,
      ) async {
    if (state.status != BatchFormStatus.ready) return;

    final checked = _validate(state.copyWith(submitted: true));
    if (checked.errors.hasAny) {
      emit(checked);
      return;
    }

    emit(checked.copyWith(status: BatchFormStatus.saving));
    try {
      final now = DateTime.now();
      final original = checked.original;
      final draft = Batch(
        id: original?.id ?? '',
        species: checked.species.trim(),
        speciesKey: checked.speciesKey,
        verified: checked.verified,
        variety: checked.variety.trim(),
        source: checked.source.trim(),
        acquiredType: checked.acquiredType,
        acquiredDate: checked.acquiredDate!,
        storageCondition: checked.storage!,
        storageNotes: checked.storageNotes.trim(),
        quantityOnHand: int.tryParse(checked.quantityText.trim()),
        experimentCount: original?.experimentCount ?? 0,
        archived: original?.archived ?? false,
        createdAt: original?.createdAt ?? now,
        updatedAt: now,
      );

      if (original == null) {
        await _repo.add(draft);
      } else {
        await _repo.update(draft);
      }
      emit(checked.copyWith(status: BatchFormStatus.saved));
    } on Failure catch (f) {
      emit(checked.copyWith(
        status: BatchFormStatus.ready,
        message: f.message,
        messageTick: checked.messageTick + 1,
      ));
    }
  }

  BatchFormState _validate(BatchFormState s) {
    final speciesError =
    s.submitted ? BatchValidators.species(s.species) : null;

    final String? dateError;
    if (s.acquiredDate == null) {
      dateError = s.submitted ? AppStrings.requiredField : null;
    } else {
      dateError = BatchValidators.acquiredDate(s.acquiredDate);
    }

    final storageError =
    s.submitted && s.storage == null ? AppStrings.chooseStorage : null;

    return s.copyWith(
      errors: BatchFormErrors(
        species: speciesError,
        date: dateError,
        storage: storageError,
        quantity: BatchValidators.quantity(s.quantityText),
        variety: BatchValidators.optionalText(s.variety),
        source: BatchValidators.optionalText(s.source),
      ),
    );
  }
}