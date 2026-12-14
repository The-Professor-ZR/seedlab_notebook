part of 'experiment_dashboard_bloc.dart';

sealed class ExperimentDashboardEvent {
  const ExperimentDashboardEvent();
}

final class DashboardStarted extends ExperimentDashboardEvent {
  const DashboardStarted(this.experimentId);

  final String experimentId;
}

final class ExperimentCompletePressed extends ExperimentDashboardEvent {
  const ExperimentCompletePressed();
}

final class ExperimentCancelPressed extends ExperimentDashboardEvent {
  const ExperimentCancelPressed();
}

final class ExperimentReopenPressed extends ExperimentDashboardEvent {
  const ExperimentReopenPressed();
}

final class ExperimentDeletePressed extends ExperimentDashboardEvent {
  const ExperimentDeletePressed();
}

final class ObservationDeletePressed extends ExperimentDashboardEvent {
  const ObservationDeletePressed(this.date);

  final DateTime date;
}