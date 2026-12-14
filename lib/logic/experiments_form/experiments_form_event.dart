

import '../../core/constants/enums.dart';

sealed class ExperimentFormEvent {
  const ExperimentFormEvent();
}

final class ExperimentFormStarted extends ExperimentFormEvent {
  const ExperimentFormStarted(this.batchId);

  final String batchId;
}

final class ExperimentFieldChanged extends ExperimentFormEvent {
  const ExperimentFieldChanged({
    this.sampleSizeText,
    this.medium,
    this.temperatureText,
    this.startDate,
    this.notes,
  });

  final String? sampleSizeText;
  final Medium? medium;
  final String? temperatureText;
  final DateTime? startDate;
  final String? notes;
}

final class ExperimentStartPressed extends ExperimentFormEvent {
  const ExperimentStartPressed();
}