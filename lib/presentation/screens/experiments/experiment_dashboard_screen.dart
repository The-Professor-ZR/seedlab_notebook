import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/experiments/widgets/compelete_suggestion_bar.dart';
import 'package:seedlab_notebook/presentation/screens/experiments/widgets/dashboard_action_row.dart';
import 'package:seedlab_notebook/presentation/screens/experiments/widgets/status_action_sheet.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/calculations/germination_calculator.dart';
import '../../../core/constants/strings.dart';
import '../../../data/model/observation.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../data/reoistory/observation_repo.dart';
import '../../../logic/experiment_dashboard/experiment_dashboard_bloc.dart';
import '../../../logic/settings/settings_bloc.dart';
import '../../widgets/charts/chart_card.dart';
import '../../widgets/charts/running_total_chart.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/loading_placeholder.dart';
import '../../widgets/common/status_chip.dart';
import '../../widgets/experiments/last_counted_label.dart';
import '../../widgets/experiments/observation_tile.dart';
import '../../widgets/experiments/result_notice.dart';
import '../../widgets/experiments/setup_summary.dart';
import '../../widgets/experiments/stats_row.dart';

class ExperimentDashboardScreen extends StatelessWidget {
  const ExperimentDashboardScreen({super.key, required this.experimentId});

  final String experimentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExperimentDashboardBloc(
        experimentRepo: context.read<ExperimentRepo>(),
        observationRepo: context.read<ObservationRepo>(),
      )..add(DashboardStarted(experimentId)),
      child: _DashboardView(experimentId: experimentId),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.experimentId});

  final String experimentId;

  static const _successMessages = {
    'Experiment completed',
    'Experiment cancelled',
    'Experiment reopened',
    'Observation deleted',
  };

  Future<void> _complete(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Complete experiment?',
      message: 'Completed experiments are locked. You can reopen it later.',
      confirmLabel: 'Complete',
    );
    if (ok && context.mounted) {
      context
          .read<ExperimentDashboardBloc>()
          .add(const ExperimentCompletePressed());
    }
  }

  Future<void> _showActions(
      BuildContext context,
      ExperimentDashboardState state,
      ) async {
    final action = await showStatusActionsSheet(
      context,
      isRunning: state.isRunning,
      isCompleted: state.isCompleted,
    );
    if (action == null || !context.mounted) return;
    final bloc = context.read<ExperimentDashboardBloc>();

    switch (action) {
      case StatusAction.complete:
        await _complete(context);
      case StatusAction.cancel:
        final ok = await showConfirmDialog(
          context,
          title: 'Cancel experiment?',
          message:
          'Seeds are not returned to the batch stock. The data is kept '
              'for reference.',
          confirmLabel: 'Cancel experiment',
          cancelLabel: 'Keep running',
          destructive: true,
        );
        if (ok) bloc.add(const ExperimentCancelPressed());
      case StatusAction.reopen:
        bloc.add(const ExperimentReopenPressed());
      case StatusAction.delete:
        final ok = await showConfirmDialog(
          context,
          title: 'Delete experiment?',
          message: AppStrings.deleteExperimentBody(
            state.observations.length,
            state.photoCount,
          ),
          confirmLabel: 'Delete experiment',
          destructive: true,
        );
        if (ok) bloc.add(const ExperimentDeletePressed());
    }
  }

  Future<void> _deleteObservation(
      BuildContext context,
      Observation observation,
      ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete observation?',
      message: observation.hasPhotos
          ? 'This will delete the observation and '
          '${observation.photos.length} photos.'
          : 'This will delete the observation.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (ok && context.mounted) {
      context
          .read<ExperimentDashboardBloc>()
          .add(ObservationDeletePressed(observation.date));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tempUnit = context.watch<SettingsBloc>().state.tempUnit;

    return MultiBlocListener(
      listeners: [
        BlocListener<ExperimentDashboardBloc, ExperimentDashboardState>(
          listenWhen: (a, b) =>
          a.status != ExperimentDashboardStatus.gone &&
              b.status == ExperimentDashboardStatus.gone,
          listener: (context, state) {
            if (state.deleted) AppSnackbar.show(context, 'Experiment deleted');
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.experiments);
            }
          },
        ),
        BlocListener<ExperimentDashboardBloc, ExperimentDashboardState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) => AppSnackbar.show(
            context,
            state.message!,
            isError: !_successMessages.contains(state.message),
          ),
        ),
      ],
      child: BlocBuilder<ExperimentDashboardBloc, ExperimentDashboardState>(
        builder: (context, state) {
          final experiment = state.experiment;
          final result = state.result;
          final loaded = state.status == ExperimentDashboardStatus.loaded &&
              experiment != null &&
              result != null;

          return Scaffold(
            appBar: AppBar(
              title: Text(experiment?.displayName ?? 'Experiment'),
              actions: [
                if (experiment != null)
                  IconButton(
                    tooltip: 'More',
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => _showActions(context, state),
                  ),
              ],
            ),
            floatingActionButton: loaded && state.isRunning
                ? FloatingActionButton.extended(
              onPressed: () =>
                  context.push(AppRoutes.newObservation(experimentId)),
              icon: const Icon(Icons.add),
              label: const Text('Add observation'),
            )
                : null,
            body: !loaded
                ? (state.status == ExperimentDashboardStatus.failure
                ? ErrorView(
              message: state.message ?? 'Could not load experiment',
              onRetry: () => context
                  .read<ExperimentDashboardBloc>()
                  .add(DashboardStarted(experimentId)),
            )
                : const LoadingPlaceholder(itemHeight: 120))
                : Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  children: [
                    Row(
                      children: [
                        StatusChip.experiment(experiment.status),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LastCountedLabel(
                            date: experiment.lastObservationDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StatsRow(
                      result: result,
                      daysPassed: experiment.daysPassed(),
                    ),
                    if (state.suggestComplete) ...[
                      const SizedBox(height: 12),
                      CompleteSuggestionBanner(
                        onComplete: () => _complete(context),
                      ),
                    ],
                    const SizedBox(height: 12),
                    ChartCard(
                      title: 'Germination over time',
                      trailing: 'Seeds',
                      child: RunningTotalChart(
                        points: state.points,
                        sampleSize: experiment.sampleSize,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SetupSummary(
                      experiment: experiment,
                      tempUnit: tempUnit,
                    ),
                    const SizedBox(height: 12),
                    DashboardActionsRow(
                      onPhotos: () => context
                          .push(AppRoutes.photoTimeline(experimentId)),
                      onReport: () => context
                          .push(AppRoutes.exportReport(experimentId)),
                      onComplete: state.isRunning
                          ? () => _complete(context)
                          : null,
                      onReopen: state.isCompleted
                          ? () => context
                          .read<ExperimentDashboardBloc>()
                          .add(const ExperimentReopenPressed())
                          : null,
                    ),
                    const SizedBox(height: 20),
                    Text('Observations',
                        style: AppTextStyles.subtitle),
                    const SizedBox(height: 8),
                    if (state.observations.isEmpty)
                      Text(
                        'No observations yet. Tap Add observation on '
                            'your next counting day.',
                        style: AppTextStyles.bodyMuted,
                      )
                    else
                      for (final o in state.observations.reversed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ObservationTile(
                            observation: o,
                            dayNumber: GerminationCalculator.dayNumber(
                              experiment.startDate,
                              o.date,
                            ),
                            canEdit: state.isRunning,
                            onTap: () => context.push(
                              AppRoutes.editObservation(
                                experimentId,
                                o.id,
                              ),
                            ),
                            onDelete: () =>
                                _deleteObservation(context, o),
                          ),
                        ),
                    const SizedBox(height: 12),
                    const ResultsNotice(),
                  ],
                ),
                if (state.isBusy)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x66FFFFFF),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}