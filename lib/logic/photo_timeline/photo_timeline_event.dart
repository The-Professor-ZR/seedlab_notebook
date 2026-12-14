
import 'package:image_picker/image_picker.dart';

sealed class PhotoTimelineEvent {
  const PhotoTimelineEvent();
}

final class TimelineStarted extends PhotoTimelineEvent {
  const TimelineStarted(this.experimentId);

  final String experimentId;
}

final class TimelinePhotoAdded extends PhotoTimelineEvent {
  const TimelinePhotoAdded({
    required this.observationId,
    required this.source,
  });

  final String observationId;
  final ImageSource source;
}

final class TimelinePhotoDeleted extends PhotoTimelineEvent {
  const TimelinePhotoDeleted({
    required this.observationId,
    required this.photoId,
  });

  final String observationId;
  final String photoId;
}