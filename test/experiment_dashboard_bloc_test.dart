import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:seedlab_notebook/core/errors/failures.dart';
import 'package:seedlab_notebook/data/model/experiment.dart';
import 'package:seedlab_notebook/data/model/observation.dart';
import 'package:seedlab_notebook/data/reoistory/experiment_repo.dart';
import 'package:seedlab_notebook/data/reoistory/observation_repo.dart';
import 'package:seedlab_notebook/logic/experiment_dashboard/experiment_dashboard_bloc.dart';

class MockExperimentRepo extends Mock implements ExperimentRepo {}

class MockObservationRepo extends Mock implements ObservationRepo {}

void main() {
  late MockExperimentRepo experiments;
  late MockObservationRepo observations;

  setUp(() {
    experiments = MockExperimentRepo();
    observations = MockObservationRepo();
  });

  blocTest<ExperimentDashboardBloc, ExperimentDashboardState>(
    'shows a failure instead of loading forever when observations fail',
    build: () {
      when(() => experiments.watchOne('e1'))
          .thenAnswer((_) => const Stream<Experiment?>.empty());
      when(() => observations.watchObservations('e1')).thenAnswer(
        (_) => Stream<List<Observation>>.error(const PermissionFailure()),
      );
      return ExperimentDashboardBloc(
        experimentRepo: experiments,
        observationRepo: observations,
      );
    },
    act: (bloc) => bloc.add(const DashboardStarted('e1')),
    expect: () => [
      isA<ExperimentDashboardState>()
          .having((s) => s.status, 'status', ExperimentDashboardStatus.failure)
          .having((s) => s.message, 'message', const PermissionFailure().message),
    ],
  );
}