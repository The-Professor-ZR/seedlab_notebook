import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/comparison/widgets/batch_chip_row.dart';
import 'package:seedlab_notebook/presentation/screens/comparison/widgets/condition_warning.dart';
import 'package:seedlab_notebook/presentation/screens/comparison/widgets/plant_picker.dart';
import 'package:seedlab_notebook/presentation/screens/comparison/widgets/result_table.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/model/experiment.dart';
import '../../../data/reoistory/comparison_repo.dart';
import '../../../logic/comparison/comparison_bloc.dart';
import '../../../logic/settings/settings_bloc.dart';
import '../../widgets/charts/chart_card.dart';
import '../../widgets/charts/comparison_bar_chart.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/loading_placeholder.dart';
import '../../widgets/experiments/result_notice.dart';

class BatchComparisonScreen extends StatelessWidget {
  const BatchComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ComparisonBloc(context.read<ComparisonRepo>())
        ..add(const ComparisonStarted()),
      child: const _ComparisonView(),
    );
  }
}

class _ComparisonView extends StatelessWidget {
  const _ComparisonView();

  Future<void> _addBatch(BuildContext context, List<Experiment> addable) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: addable
              .map(
                (e) => ListTile(
              title: Text(
                '${e.storageCondition.label} · '
                    '${AppDateUtils.format(e.startDate)}',
              ),
              subtitle: Text(
                '${e.germinationPercent.toStringAsFixed(1)}% · '
                    '${e.sampleSize} seeds',
              ),
              onTap: () => Navigator.of(sheetContext).pop(e.id),
            ),
          )
              .toList(),
        ),
      ),
    );
    if (id != null && context.mounted) {
      context.read<ComparisonBloc>().add(ComparisonBatchAdded(id));
    }
  }

  Future<void> _refresh(BuildContext context) async {
    context.read<ComparisonBloc>().add(const ComparisonStarted());
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  @override
  Widget build(BuildContext context) {
    final tempUnit = context.watch<SettingsBloc>().state.tempUnit;

    return BlocListener<ComparisonBloc, ComparisonState>(
      listenWhen: (a, b) =>
      a.messageTick != b.messageTick && b.message != null,
      listener: (context, state) =>
          AppSnackbar.show(context, state.message!, isError: true),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.swap_vert, color: AppColors.primary),
              const SizedBox(width: 10),
              const Text('Batch Comparison'),
            ],
          ),
        ),
        body: BlocBuilder<ComparisonBloc, ComparisonState>(
          builder: (context, state) {
            if (state.status == ComparisonStatus.loading) {
              return const LoadingPlaceholder(itemHeight: 120);
            }
            if (state.status == ComparisonStatus.failure) {
              return ErrorView(
                message: state.message ?? 'Could not load comparison',
                onRetry: () => context
                    .read<ComparisonBloc>()
                    .add(const ComparisonStarted()),
              );
            }
            if (state.hasNoCompleted) {
              return RefreshIndicator(
                onRefresh: () => _refresh(context),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: const EmptyState(
                        icon: Icons.swap_vert,
                        title: 'Nothing to compare yet',
                        message: AppStrings.noCompletedExperiments,
                      ),
                    ),
                  ],
                ),
              );
            }

            final bloc = context.read<ComparisonBloc>();
            final result = state.result;

            return RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  PlantPicker(
                    options: state.speciesOptions,
                    selected: state.selectedSpecies,
                    onSelected: (s) => bloc.add(ComparisonPlantSelected(s)),
                  ),
                  const SizedBox(height: 6),
                  Text('Pick 2 to 4 batches of the same plant.',
                      style: AppTextStyles.caption),
                  const SizedBox(height: 12),
                  if (state.isLoadingPlant)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.notEnoughForPlant)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Text(
                        AppStrings.noCompletedExperiments,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMuted,
                      ),
                    )
                  else if (state.selectedSpecies != null) ...[
                      BatchChipRow(
                        selected: state.selected,
                        onRemove: (e) => bloc.add(ComparisonBatchRemoved(e.id)),
                        onAdd: state.canAddMore
                            ? () => _addBatch(context, state.addable)
                            : null,
                      ),
                      const SizedBox(height: 12),
                      if (result == null)
                        Text(
                          'Pick at least 2 batches to compare.',
                          style: AppTextStyles.bodyMuted,
                        )
                      else ...[
                        if (result.hasWarning) ...[
                          ConditionsWarning(message: result.warningMessage),
                          const SizedBox(height: 12),
                        ],
                        ChartCard(
                          title: 'Germination',
                          trailing: 'Completed tests',
                          child: ComparisonBarChart(
                            bars: [
                              for (var i = 0; i < result.entries.length; i++)
                                ComparisonBarData(
                                  label: comparisonLabel(
                                    result.entries[i].experiment,
                                    result.entries
                                        .map((e) => e.experiment)
                                        .toList(),
                                  ),
                                  value: result
                                      .entries[i].experiment.germinationPercent,
                                  color: comparisonColors[
                                  i % comparisonColors.length],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ResultTable(
                          result: result,
                          tempUnit: tempUnit,
                          onBatchTap: (e) =>
                              context.go(AppRoutes.batchDetail(e.batchId)),
                        ),
                        const SizedBox(height: 12),
                        const ResultsNotice(),
                      ],
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}