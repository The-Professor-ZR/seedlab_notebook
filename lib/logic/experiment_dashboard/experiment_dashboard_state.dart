part of 'experiment_dashboard_bloc.dart';

enum ExperimentDashboardStatus { loading, loaded, failure, gone }

class ExperimentDashboardState {
  const ExperimentDashboardState({
    this.status = ExperimentDashboardStatus.loading,
    this.experiment,
    this.observations = const [],
    this.observationsReady = false,
    this.result,
    this.points = const [],
    this.isBusy = false,
    this.deleted = false,
    this.message,
    this.messageTick = 0,
  });

  final ExperimentDashboardStatus status;
  final Experiment? experiment;
  final List<Observation> observations;
  final bool observationsReady;
  final GerminationResult? result;
  final List<RunningPoint> points;
  final bool isBusy;
  final bool deleted;
  final String? message;
  final int messageTick;

  bool get isRunning => experiment?.status == ExperimentStatus.running;

  bool get isCompleted => experiment?.status == ExperimentStatus.completed;

  bool get suggestComplete =>
      isRunning &&
          observations.isNotEmpty &&
          (result?.seedsLeft ?? 1) == 0;

  int get photoCount =>
      observations.fold<int>(0, (sum, o) => sum + o.photos.length);

  ExperimentDashboardState copyWith({
    ExperimentDashboardStatus? status,
    Experiment? experiment,
    List<Observation>? observations,
    bool? observationsReady,
    GerminationResult? result,
    List<RunningPoint>? points,
    bool? isBusy,
    bool? deleted,
    String? message,
    int? messageTick,
  }) {
    return ExperimentDashboardState(
      status: status ?? this.status,
      experiment: experiment ?? this.experiment,
      observations: observations ?? this.observations,
      observationsReady: observationsReady ?? this.observationsReady,
      result: result ?? this.result,
      points: points ?? this.points,
      isBusy: isBusy ?? this.isBusy,
      deleted: deleted ?? this.deleted,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}