




import '../../data/model/experiment.dart';
import '../../data/model/observation.dart';
import '../../data/model/observation_photo.dart';

enum ObservationFormStatus { loading, ready, saving, saved, loadFailed }

class ObservationErrors {
  const ObservationErrors({
    this.date,
    this.germinated,
    this.failed,
    this.totals,
    this.entry,
  });

  final String? date;
  final String? germinated;
  final String? failed;
  final String? totals;
  final String? entry;

  bool get hasAny =>
      date != null ||
          germinated != null ||
          failed != null ||
          totals != null ||
          entry != null;
}

class ObservationFormState {
  const ObservationFormState({
    this.status = ObservationFormStatus.loading,
    this.experiment,
    this.observations = const [],
    this.originalDate,
    DateTime? date,
    this.newGerminatedText = '',
    this.failedText = '',
    this.note = '',
    this.photos = const [],
    this.addedPhotoIds = const {},
    this.dayNumber = 0,
    this.seedsLeftBefore = 0,
    this.seedsLeftAfter = 0,
    this.errors = const ObservationErrors(),
    this.isDirty = false,
    this.message,
    this.messageTick = 0,
    this.permissionTick = 0,
  }) : _date = date;

  final ObservationFormStatus status;
  final Experiment? experiment;
  final List<Observation> observations;
  final DateTime? originalDate;
  final DateTime? _date;
  final String newGerminatedText;
  final String failedText;
  final String note;
  final List<ObservationPhoto> photos;
  final Set<String> addedPhotoIds;
  final int dayNumber;
  final int seedsLeftBefore;
  final int seedsLeftAfter;
  final ObservationErrors errors;
  final bool isDirty;
  final String? message;
  final int messageTick;
  final int permissionTick;

  DateTime get date => _date ?? DateTime.now();

  bool get isEditing => originalDate != null;

  bool get isSaving => status == ObservationFormStatus.saving;

  int get newGerminated => int.tryParse(newGerminatedText.trim()) ?? 0;

  int get failed => int.tryParse(failedText.trim()) ?? 0;

  bool get willFinishExperiment =>
      seedsLeftAfter == 0 && (newGerminated + failed) > 0 && !errors.hasAny;

  ObservationFormState copyWith({
    ObservationFormStatus? status,
    Experiment? experiment,
    List<Observation>? observations,
    DateTime? originalDate,
    DateTime? date,
    String? newGerminatedText,
    String? failedText,
    String? note,
    List<ObservationPhoto>? photos,
    Set<String>? addedPhotoIds,
    int? dayNumber,
    int? seedsLeftBefore,
    int? seedsLeftAfter,
    ObservationErrors? errors,
    bool? isDirty,
    String? message,
    int? messageTick,
    int? permissionTick,
  }) {
    return ObservationFormState(
      status: status ?? this.status,
      experiment: experiment ?? this.experiment,
      observations: observations ?? this.observations,
      originalDate: originalDate ?? this.originalDate,
      date: date ?? _date,
      newGerminatedText: newGerminatedText ?? this.newGerminatedText,
      failedText: failedText ?? this.failedText,
      note: note ?? this.note,
      photos: photos ?? this.photos,
      addedPhotoIds: addedPhotoIds ?? this.addedPhotoIds,
      dayNumber: dayNumber ?? this.dayNumber,
      seedsLeftBefore: seedsLeftBefore ?? this.seedsLeftBefore,
      seedsLeftAfter: seedsLeftAfter ?? this.seedsLeftAfter,
      errors: errors ?? this.errors,
      isDirty: isDirty ?? this.isDirty,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
      permissionTick: permissionTick ?? this.permissionTick,
    );
  }
}