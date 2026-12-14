import '../../core/constants/enums.dart';
import '../../data/model/batch.dart';


enum ExperimentFormStatus { loading, ready, saving, saved, loadFailed }

class ExperimentFormErrors {
  const ExperimentFormErrors({
    this.sampleSize,
    this.temperature,
    this.startDate,
  });

  final String? sampleSize;
  final String? temperature;
  final String? startDate;

  bool get hasAny =>
      sampleSize != null || temperature != null || startDate != null;
}

class ExperimentFormState {
  const ExperimentFormState({
    this.status = ExperimentFormStatus.loading,
    this.batch,
    this.sampleSizeText = '',
    this.medium = Medium.paperTowel,
    this.temperatureText = '',
    DateTime? startDate,
    this.notes = '',
    this.errors = const ExperimentFormErrors(),
    this.submitted = false,
    this.isDirty = false,
    this.experimentId,
    this.message,
    this.messageTick = 0,
  }) : _startDate = startDate;

  final ExperimentFormStatus status;
  final Batch? batch;
  final String sampleSizeText;
  final Medium medium;
  final String temperatureText;
  final DateTime? _startDate;
  final String notes;
  final ExperimentFormErrors errors;
  final bool submitted;
  final bool isDirty;
  final String? experimentId;
  final String? message;
  final int messageTick;

  DateTime get startDate => _startDate ?? DateTime.now();

  int? get stock => batch?.quantityOnHand;

  bool get isSaving => status == ExperimentFormStatus.saving;

  ExperimentFormState copyWith({
    ExperimentFormStatus? status,
    Batch? batch,
    String? sampleSizeText,
    Medium? medium,
    String? temperatureText,
    DateTime? startDate,
    String? notes,
    ExperimentFormErrors? errors,
    bool? submitted,
    bool? isDirty,
    String? experimentId,
    String? message,
    int? messageTick,
  }) {
    return ExperimentFormState(
      status: status ?? this.status,
      batch: batch ?? this.batch,
      sampleSizeText: sampleSizeText ?? this.sampleSizeText,
      medium: medium ?? this.medium,
      temperatureText: temperatureText ?? this.temperatureText,
      startDate: startDate ?? _startDate,
      notes: notes ?? this.notes,
      errors: errors ?? this.errors,
      submitted: submitted ?? this.submitted,
      isDirty: isDirty ?? this.isDirty,
      experimentId: experimentId ?? this.experimentId,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}