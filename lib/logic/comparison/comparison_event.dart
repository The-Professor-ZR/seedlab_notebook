part of 'comparison_bloc.dart';

sealed class ComparisonEvent {
  const ComparisonEvent();
}

final class ComparisonStarted extends ComparisonEvent {
  const ComparisonStarted();
}

final class ComparisonPlantSelected extends ComparisonEvent {
  const ComparisonPlantSelected(this.species);

  final String species;
}

final class ComparisonBatchAdded extends ComparisonEvent {
  const ComparisonBatchAdded(this.experimentId);

  final String experimentId;
}

final class ComparisonBatchRemoved extends ComparisonEvent {
  const ComparisonBatchRemoved(this.experimentId);

  final String experimentId;
}