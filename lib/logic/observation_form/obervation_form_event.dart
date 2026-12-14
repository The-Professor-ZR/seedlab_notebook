
import 'package:image_picker/image_picker.dart';

sealed class ObservationFormEvent {
  const ObservationFormEvent();
}

final class ObservationFormStarted extends ObservationFormEvent {
  const ObservationFormStarted({
    required this.experimentId,
    this.observationDate,
  });

  final String experimentId;
  final DateTime? observationDate;
}

final class ObservationDateChanged extends ObservationFormEvent {
  const ObservationDateChanged(this.date);

  final DateTime date;
}

final class ObservationGerminatedChanged extends ObservationFormEvent {
  const ObservationGerminatedChanged(this.value);

  final String value;
}

final class ObservationFailedChanged extends ObservationFormEvent {
  const ObservationFailedChanged(this.value);

  final String value;
}

final class ObservationNoteChanged extends ObservationFormEvent {
  const ObservationNoteChanged(this.value);

  final String value;
}

final class ObservationPhotoRequested extends ObservationFormEvent {
  const ObservationPhotoRequested(this.source);

  final ImageSource source;
}

final class ObservationPhotoRemoved extends ObservationFormEvent {
  const ObservationPhotoRemoved(this.photoId);

  final String photoId;
}

final class ObservationSubmitted extends ObservationFormEvent {
  const ObservationSubmitted();
}