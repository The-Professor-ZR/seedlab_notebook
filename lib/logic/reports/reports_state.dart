
import '../../data/model/experiment.dart';

enum ReportStatus { loading, ready, generating, done, failure, loadFailed }

class ReportState {
  const ReportState({
    this.status = ReportStatus.loading,
    this.experiment,
    this.includePhotos = true,
    this.includeChart = true,
    this.photoCount = 0,
    this.progress = 0,
    this.message,
    this.messageTick = 0,
  });

  final ReportStatus status;
  final Experiment? experiment;
  final bool includePhotos;
  final bool includeChart;
  final int photoCount;
  final double progress;
  final String? message;
  final int messageTick;

  bool get isGenerating => status == ReportStatus.generating;

  ReportState copyWith({
    ReportStatus? status,
    Experiment? experiment,
    bool? includePhotos,
    bool? includeChart,
    int? photoCount,
    double? progress,
    String? message,
    int? messageTick,
  }) {
    return ReportState(
      status: status ?? this.status,
      experiment: experiment ?? this.experiment,
      includePhotos: includePhotos ?? this.includePhotos,
      includeChart: includeChart ?? this.includeChart,
      photoCount: photoCount ?? this.photoCount,
      progress: progress ?? this.progress,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}