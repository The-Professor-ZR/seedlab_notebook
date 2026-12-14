import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seedlab_notebook/logic/reports/reports_event.dart';
import 'package:seedlab_notebook/logic/reports/reports_state.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../core/constants/strings.dart';
import '../../core/errors/failures.dart';
import '../../data/reoistory/experiment_repo.dart';
import '../../data/reoistory/observation_repo.dart';
import '../../service/report_pdf_service.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  ReportBloc({
    required ExperimentRepo experimentRepo,
    required ObservationRepo observationRepo,
    required ReportPdfService pdfService,
  })  : _experiments = experimentRepo,
        _observations = observationRepo,
        _pdf = pdfService,
        super(const ReportState()) {
    on<ReportStarted>(_onStarted, transformer: restartable());
    on<ReportOptionsChanged>(_onOptionsChanged);
    on<ReportGeneratePressed>(_onGenerate, transformer: droppable());
  }

  final ExperimentRepo _experiments;
  final ObservationRepo _observations;
  final ReportPdfService _pdf;

  Future<void> _onStarted(
      ReportStarted event,
      Emitter<ReportState> emit,
      ) async {
    emit(const ReportState());
    try {
      final experiment = await _experiments.getExperiment(event.experimentId);
      if (experiment == null) throw const NotFoundFailure('Experiment not found');
      final observations =
      await _observations.getObservations(event.experimentId);
      emit(ReportState(
        status: ReportStatus.ready,
        experiment: experiment,
        photoCount:
        observations.fold<int>(0, (sum, o) => sum + o.photos.length),
      ));
    } on Failure catch (f) {
      emit(ReportState(status: ReportStatus.loadFailed, message: f.message));
    }
  }

  void _onOptionsChanged(
      ReportOptionsChanged event,
      Emitter<ReportState> emit,
      ) {
    emit(state.copyWith(
      includePhotos: event.includePhotos,
      includeChart: event.includeChart,
    ));
  }

  Future<void> _onGenerate(
      ReportGeneratePressed event,
      Emitter<ReportState> emit,
      ) async {
    final experiment = state.experiment;
    if (experiment == null) return;

    emit(state.copyWith(status: ReportStatus.generating, progress: 0));
    try {
      final observations = await _observations.getObservations(experiment.id);
      final bytes = await _pdf.build(
        experiment: experiment,
        observations: observations,
        includePhotos: state.includePhotos,
        includeChart: state.includeChart,
        onProgress: (value) {
          if (!emit.isDone) emit(state.copyWith(progress: value));
        },
      );
      await _pdf.share(bytes, _pdf.fileName(experiment));
      emit(state.copyWith(status: ReportStatus.done, progress: 1));
    } catch (_) {
      emit(state.copyWith(
        status: ReportStatus.failure,
        message: AppStrings.reportFailed,
        messageTick: state.messageTick + 1,
      ));
    }
  }
}