import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../logic/experiments/experiments_bloc.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/common/loading_placeholder.dart';
import '../../widgets/experiments/experiment_card.dart';
import '../../widgets/experiments/recent_experiment_tile.dart';
import '../../widgets/experiments/status_filter_chip.dart';
import '../../widgets/experiments/summary_card.dart';
import '../library/widgets/search_field.dart';

class ExperimentsListScreen extends StatelessWidget {
  const ExperimentsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExperimentsBloc(context.read<ExperimentRepo>())
        ..add(const ExperimentsStarted()),
      child: const _ExperimentsView(),
    );
  }
}

class _ExperimentsView extends StatelessWidget {
  const _ExperimentsView();

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.science_outlined, color: AppColors.primary),
            const SizedBox(width: 10),
            const Text('Experiments'),
          ],
        ),
      ),
      body: BlocBuilder<ExperimentsBloc, ExperimentsState>(
        builder: (context, state) {
          switch (state.status) {
            case ExperimentsStatus.loading:
              return const LoadingPlaceholder(itemHeight: 110);
            case ExperimentsStatus.failure:
              return ErrorView(
                message: state.message ?? 'Could not load experiments',
                onRetry: () =>
                    context
                        .read<ExperimentsBloc>()
                        .add(const ExperimentsStarted()),
              );
            case ExperimentsStatus.loaded:
              if (state.isEmpty) {
                return EmptyState(
                  icon: Icons.science_outlined,
                  title: AppStrings.noExperimentsTitle,
                  message: 'Open a batch and tap Start experiment.',
                  actionLabel: 'Go to Library',
                  onAction: () => context.go(AppRoutes.library),
                );
              }
              final bloc = context.read<ExperimentsBloc>();
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  SummaryCard(
                    total: state.totalCount,
                    completed: state.completedCount,
                    running: state.runningCount,
                  ),
                  const SizedBox(height: 12),
                  SearchField(
                    hint: 'Search by plant',
                    initialValue: state.query,
                    onChanged: (q) => bloc.add(ExperimentsSearchChanged(q)),
                  ),
                  const SizedBox(height: 8),
                  Transform.translate(
                    offset: const Offset(-16, 0),
                    child: SizedBox(
                      width: MediaQuery
                          .of(context)
                          .size
                          .width,
                      child: StatusFilterChips(
                        selected: state.filter,
                        onSelected: (f) =>
                            bloc.add(ExperimentsStatusFilterChanged(f)),
                      ),
                    ),
                  ),
                  if (state.hasNoMatches)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: EmptyState(
                        icon: Icons.search_off,
                        title: 'No experiments match',
                        message: 'Try a different search or filter.',
                      ),
                    ),
                  if (state.active.isNotEmpty) ...[
                    _label('ACTIVE'),
                    for (final e in state.active)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ExperimentCard(
                          experiment: e,
                          onTap: () =>
                              context
                                  .push(AppRoutes.experimentDashboard(e.id)),
                        ),
                      ),
                  ],
                  if (state.recent.isNotEmpty) ...[
                    _label('RECENT'),
                    for (final e in state.recent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: RecentExperimentTile(
                          experiment: e,
                          onTap: () =>
                              context
                                  .push(AppRoutes.experimentDashboard(e.id)),
                        ),
                      ),
                  ],
                ],
              );
          }
        },
      ),
    );
  }
}
