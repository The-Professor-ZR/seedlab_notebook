part of 'experiments_bloc.dart';

sealed class ExperimentsEvent {
  const ExperimentsEvent();
}

final class ExperimentsStarted extends ExperimentsEvent {
  const ExperimentsStarted();
}

final class ExperimentsStatusFilterChanged extends ExperimentsEvent {
  const ExperimentsStatusFilterChanged(this.filter);

  final ExperimentFilter filter;
}

final class ExperimentsSearchChanged extends ExperimentsEvent {
  const ExperimentsSearchChanged(this.query);

  final String query;
}