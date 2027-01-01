import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/library/widgets/avatar_button.dart';
import 'package:seedlab_notebook/presentation/screens/library/widgets/library_header.dart';
import 'package:seedlab_notebook/presentation/screens/library/widgets/search_field.dart';
import '../../../app/app_router.dart';
import '../../../core/constants/strings.dart';
import '../../../data/reoistory/batch_repo.dart';
import '../../../logic/batch/batch_bloc.dart';
import '../../../logic/batch/batch_state.dart';
import '../../../logic/batch/batches_event.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/loading_placeholder.dart';
import '../../widgets/library/add_batch_fab.dart';
import '../../widgets/library/batch_card.dart';
import '../../widgets/library/filter_chips.dart';

class SeedLibraryScreen extends StatelessWidget {
  const SeedLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      BatchesBloc(context.read<BatchRepo>())..add(const BatchesStarted()),
      child: const _LibraryView(),
    );
  }
}

class _LibraryView extends StatelessWidget {
  const _LibraryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
                        ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                cacheWidth: 96,
                semanticLabel: 'SeedLab Notebook logo',
              ),
            ),
            const SizedBox(width: 10),
            const Text('Seed Library'),
          ],
        ),
        actions: const [AvatarButton(), SizedBox(width: 8)],
      ),
      floatingActionButton:
      AddBatchFab(onPressed: () => context.push(AppRoutes.addBatch)),
      body: BlocBuilder<BatchesBloc, BatchesState>(
        builder: (context, state) {
          switch (state.status) {
            case BatchesStatus.loading:
              return const LoadingPlaceholder();
            case BatchesStatus.failure:
              return ErrorView(
                message: state.message ?? 'Could not load batches',
                onRetry: () =>
                    context.read<BatchesBloc>().add(const BatchesStarted()),
              );
            case BatchesStatus.loaded:
              if (state.isLibraryEmpty) {
                return EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: AppStrings.noBatchesTitle,
                  message: 'Save your seed batches here to start testing.',
                  actionLabel: AppStrings.noBatchesAction,
                  onAction: () => context.push(AppRoutes.addBatch),
                );
              }
              final bloc = context.read<BatchesBloc>();
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: LibraryHeader(
                        batchCount: state.activeCount,
                        seedCount: state.totalSeeds,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SearchField(
                      hint: 'Search plant, type, source',
                      initialValue: state.query,
                      onChanged: (q) => bloc.add(BatchesSearchChanged(q)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  BatchFilterChips(
                    selected: state.filter,
                    onSelected: (f) => bloc.add(BatchesFilterChanged(f)),
                  ),
                  Expanded(
                    child: state.hasNoMatches
                        ? const EmptyState(
                      icon: Icons.search_off,
                      title: 'No batches match',
                      message: 'Try a different search or filter.',
                    )
                        : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: state.visible.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final batch = state.visible[index];
                        return BatchCard(
                          batch: batch,
                          onTap: () => context
                              .push(AppRoutes.batchDetail(batch.id)),
                        );
                      },
                    ),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}