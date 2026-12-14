import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/species_not_available.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/species_result_tile.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../data/reoistory/species_repo.dart';
import '../../../logic/species_search/species_search_bloc.dart';
import '../../../logic/species_search/species_search_state.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/text_input_dialog.dart';

class PlantSearchScreen extends StatelessWidget {
  const PlantSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SpeciesSearchBloc(context.read<SpeciesRepo>()),
      child: const _PlantSearchView(),
    );
  }
}

class _PlantSearchView extends StatefulWidget {
  const _PlantSearchView();

  @override
  State<_PlantSearchView> createState() => _PlantSearchViewState();
}

class _PlantSearchViewState extends State<_PlantSearchView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _enterByHand() async {
    final name = await showTextInputDialog(
      context,
      title: 'Enter plant name',
      label: 'Scientific or common name',
      confirmLabel: 'Use this name',
      initialValue: _controller.text.trim(),
    );
    if (name != null && mounted) {
      context.read<SpeciesSearchBloc>().add(SpeciesManualNameEntered(name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SpeciesSearchBloc>();

    return MultiBlocListener(
      listeners: [
        BlocListener<SpeciesSearchBloc, SpeciesSearchState>(
          listenWhen: (a, b) =>
          a.status != b.status && b.status == SpeciesSearchStatus.selected,
          listener: (context, state) => context.pop(state.selected),
        ),
        BlocListener<SpeciesSearchBloc, SpeciesSearchState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) =>
              AppSnackbar.show(context, state.message!, isError: true),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Plant Search')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: AppTextStyles.body,
                onChanged: (v) => bloc.add(SpeciesQueryChanged(v)),
                decoration: const InputDecoration(
                  hintText: 'Search plant name',
                  prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<SpeciesSearchBloc, SpeciesSearchState>(
                builder: (context, state) {
                  switch (state.status) {
                    case SpeciesSearchStatus.idle:
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              'Type at least 3 letters to search plant names.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMuted,
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _enterByHand,
                              child: const Text('Enter name by hand'),
                            ),
                          ],
                        ),
                      );
                    case SpeciesSearchStatus.loading:
                    case SpeciesSearchStatus.verifying:
                    case SpeciesSearchStatus.selected:
                      return const Center(child: CircularProgressIndicator());
                    case SpeciesSearchStatus.empty:
                      return EmptyState(
                        icon: Icons.search_off,
                        title: AppStrings.noSpeciesFound,
                        message: AppStrings.noSpeciesHint,
                        actionLabel: 'Enter name by hand',
                        onAction: _enterByHand,
                      );
                    case SpeciesSearchStatus.failure:
                      return SpeciesNotAvailable(
                        onRetry: () => bloc.add(const SpeciesRetryPressed()),
                        onManual: _enterByHand,
                      );
                    case SpeciesSearchStatus.results:
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          if (state.fromCache)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Showing saved results',
                                style: AppTextStyles.caption,
                              ),
                            ),
                          for (final species in state.results)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SpeciesResultTile(
                                species: species,
                                onTap: () => context.pop(species),
                              ),
                            ),
                          TextButton(
                            onPressed: _enterByHand,
                            child: const Text('Enter name by hand'),
                          ),
                        ],
                      );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}