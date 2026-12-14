import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/batch_experiments_list.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/batch_info_card.dart';

import '../../../app/app_router.dart';
import '../../../core/constants/strings.dart';
import '../../../data/reoistory/batch_repo.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../logic/batch_detail/batch_detail_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/loading_placeholder.dart';

class BatchDetailScreen extends StatelessWidget {
  const BatchDetailScreen({super.key, required this.batchId});

  final String batchId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BatchDetailBloc(
        batchRepo: context.read<BatchRepo>(),
        experimentRepo: context.read<ExperimentRepo>(),
      )..add(BatchDetailStarted(batchId)),
      child: _BatchDetailView(batchId: batchId),
    );
  }
}

enum _BatchAction { edit, hide, delete }

class _BatchDetailView extends StatelessWidget {
  const _BatchDetailView({required this.batchId});

  final String batchId;

  Future<void> _onAction(
      BuildContext context,
      _BatchAction action,
      BatchDetailState state,
      ) async {
    final batch = state.batch;
    if (batch == null) return;
    final bloc = context.read<BatchDetailBloc>();

    switch (action) {
      case _BatchAction.edit:
        context.push(AppRoutes.editBatch(batch.id));
      case _BatchAction.hide:
        if (batch.archived) {
          bloc.add(const BatchHidePressed());
          return;
        }
        final ok = await showConfirmDialog(
          context,
          title: 'Hide this batch?',
          message:
          'Hidden batches are not shown in the main list, but their '
              'experiments are kept.',
          confirmLabel: 'Hide',
        );
        if (ok) bloc.add(const BatchHidePressed());
      case _BatchAction.delete:
        if (!state.canDelete) {
          AppSnackbar.show(context, AppStrings.deleteBatchBlocked,
              isError: true);
          return;
        }
        final ok = await showConfirmDialog(
          context,
          title: 'Delete this batch?',
          message: 'This will permanently delete ${batch.displayName}.',
          confirmLabel: 'Delete batch',
          destructive: true,
        );
        if (ok) bloc.add(const BatchDeletePressed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BatchDetailBloc, BatchDetailState>(
          listenWhen: (a, b) =>
          a.status != BatchDetailStatus.gone &&
              b.status == BatchDetailStatus.gone,
          listener: (context, state) {
            if (state.deleted) AppSnackbar.show(context, 'Batch deleted');
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.library);
            }
          },
        ),
        BlocListener<BatchDetailBloc, BatchDetailState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) =>
              AppSnackbar.show(context, state.message!),
        ),
      ],
      child: BlocBuilder<BatchDetailBloc, BatchDetailState>(
        builder: (context, state) {
          final batch = state.batch;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Batch Detail'),
              actions: [
                if (batch != null)
                  PopupMenuButton<_BatchAction>(
                    onSelected: (a) => _onAction(context, a, state),
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: _BatchAction.edit,
                        child: Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: _BatchAction.hide,
                        child: Text(batch.archived ? 'Restore' : 'Hide'),
                      ),
                      const PopupMenuItem(
                        value: _BatchAction.delete,
                        child: Text('Delete'),
                      ),
                    ],
                  ),
              ],
            ),
            body: switch (state.status) {
              BatchDetailStatus.loading => const LoadingPlaceholder(
                itemCount: 3,
                itemHeight: 140,
              ),
              BatchDetailStatus.failure => ErrorView(
                message: state.message ?? 'Could not load the batch',
                onRetry: () => context
                    .read<BatchDetailBloc>()
                    .add(BatchDetailStarted(batchId)),
              ),
              BatchDetailStatus.gone =>
              const Center(child: CircularProgressIndicator()),
              BatchDetailStatus.loaded when batch != null => ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  BatchInfoCard(batch: batch),
                  const SizedBox(height: 16),
                  if (!batch.archived)
                    AppButton(
                      label: 'Start experiment',
                      icon: Icons.science_outlined,
                      onPressed: () =>
                          context.push(AppRoutes.newExperiment(batch.id)),
                    ),
                  if (!batch.archived) const SizedBox(height: 20),
                  BatchExperimentsList(
                    experiments: state.experiments,
                    onTap: (e) =>
                        context.go(AppRoutes.experimentDashboard(e.id)),
                  ),
                ],
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          );
        },
      ),
    );
  }
}