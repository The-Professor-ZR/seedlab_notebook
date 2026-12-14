
import '../../core/constants/enums.dart';
import '../../data/model/experiment.dart';
import '../../data/model/observation_photo.dart';

enum PhotoTimelineStatus { loading, loaded, failure }

class PhotoDayGroup {
  const PhotoDayGroup({
    required this.observationId,
    required this.date,
    required this.dayNumber,
    required this.newGerminated,
    required this.photos,
  });

  final String observationId;
  final DateTime date;
  final int dayNumber;
  final int newGerminated;
  final List<ObservationPhoto> photos;
}

class PhotoTimelineState {
  const PhotoTimelineState({
    this.status = PhotoTimelineStatus.loading,
    this.experiment,
    this.groups = const [],
    this.observationDays = const [],
    this.missingPhotoIds = const {},
    this.message,
    this.messageTick = 0,
    this.permissionTick = 0,
    this.deletedTick = 0,
  });

  final PhotoTimelineStatus status;
  final Experiment? experiment;
  final List<PhotoDayGroup> groups;
  final List<({String id, DateTime date})> observationDays;
  final Set<String> missingPhotoIds;
  final String? message;
  final int messageTick;
  final int permissionTick;
  final int deletedTick;

  bool get canEdit => experiment?.status == ExperimentStatus.running;

  bool get isEmpty => groups.isEmpty;

  int get photoCount => groups.fold<int>(0, (sum, g) => sum + g.photos.length);

  ({PhotoDayGroup group, ObservationPhoto photo})? find(String photoId) {
    for (final group in groups) {
      for (final photo in group.photos) {
        if (photo.id == photoId) return (group: group, photo: photo);
      }
    }
    return null;
  }

  PhotoTimelineState copyWith({
    PhotoTimelineStatus? status,
    Experiment? experiment,
    List<PhotoDayGroup>? groups,
    List<({String id, DateTime date})>? observationDays,
    Set<String>? missingPhotoIds,
    String? message,
    int? messageTick,
    int? permissionTick,
    int? deletedTick,
  }) {
    return PhotoTimelineState(
      status: status ?? this.status,
      experiment: experiment ?? this.experiment,
      groups: groups ?? this.groups,
      observationDays: observationDays ?? this.observationDays,
      missingPhotoIds: missingPhotoIds ?? this.missingPhotoIds,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
      permissionTick: permissionTick ?? this.permissionTick,
      deletedTick: deletedTick ?? this.deletedTick,
    );
  }
}