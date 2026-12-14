
sealed class ReportEvent {
  const ReportEvent();
}

final class ReportStarted extends ReportEvent {
  const ReportStarted(this.experimentId);

  final String experimentId;
}

final class ReportOptionsChanged extends ReportEvent {
  const ReportOptionsChanged({this.includePhotos, this.includeChart});

  final bool? includePhotos;
  final bool? includeChart;
}

final class ReportGeneratePressed extends ReportEvent {
  const ReportGeneratePressed();
}