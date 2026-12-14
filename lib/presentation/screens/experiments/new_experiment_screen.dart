
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/experiments/widgets/medium_selector.dart';
import 'package:seedlab_notebook/presentation/screens/experiments/widgets/stock_hint.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../core/constants/enums.dart';
import '../../../data/reoistory/batch_repo.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../logic/experiments_form/experiments_form_bloc.dart';
import '../../../logic/experiments_form/experiments_form_event.dart';
import '../../../logic/experiments_form/experiments_form_state.dart';
import '../../../logic/settings/settings_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/discard_guard.dart';
import '../../widgets/common/error_view.dart';
import '../batch/widgets/date_field.dart';

class NewExperimentScreen extends StatelessWidget {
  const NewExperimentScreen({super.key, required this.batchId});

  final String batchId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExperimentFormBloc(
        experimentRepo: context.read<ExperimentRepo>(),
        batchRepo: context.read<BatchRepo>(),
      )..add(ExperimentFormStarted(batchId)),
      child: _NewExperimentView(batchId: batchId),
    );
  }
}

class _NewExperimentView extends StatelessWidget {
  const _NewExperimentView({required this.batchId});

  final String batchId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ExperimentFormBloc, ExperimentFormState>(
          listenWhen: (a, b) =>
          a.status != b.status &&
              b.status == ExperimentFormStatus.saved,
          listener: (context, state) {
            AppSnackbar.show(
              context,
              AppStrings.experimentStarted,
            );
            context.go(
              AppRoutes.experimentDashboard(state.experimentId!),
            );
          },
        ),
        BlocListener<ExperimentFormBloc, ExperimentFormState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick &&
              b.message != null,
          listener: (context, state) =>
              AppSnackbar.show(
                context,
                state.message!,
                isError: true,
              ),
        ),
      ],
      child: BlocBuilder<ExperimentFormBloc, ExperimentFormState>(
        builder: (context, state) {
          return DiscardGuard(
            isDirty:
            state.isDirty &&
                state.status != ExperimentFormStatus.saved,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('New Experiment'),
              ),
              body: switch (state.status) {
                ExperimentFormStatus.loading =>
                const Center(
                  child: CircularProgressIndicator(),
                ),
                ExperimentFormStatus.loadFailed => ErrorView(
                  message:
                  state.message ?? 'Could not load the batch',
                  onRetry: () => context
                      .read<ExperimentFormBloc>()
                      .add(ExperimentFormStarted(batchId)),
                ),
                _ => _ExperimentForm(state: state),
              },
            ),
          );
        },
      ),
    );
  }
}

class _ExperimentForm extends StatefulWidget {
  const _ExperimentForm({required this.state});

  final ExperimentFormState state;

  @override
  State<_ExperimentForm> createState() =>
      _ExperimentFormState();
}

class _ExperimentFormState extends State<_ExperimentForm> {
  final _size = TextEditingController();
  final _temperature = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _size.dispose();
    _temperature.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final bloc = context.read<ExperimentFormBloc>();
    final batch = s.batch!;

    // Read globally selected temperature unit.
    final tempUnit =
        context.watch<SettingsBloc>().state.tempUnit;

    final tempSymbol =
    tempUnit == TempUnit.celsius ? '°C' : '°F';

    final tempHint = tempUnit == TempUnit.celsius
        ? 'Between 0 and 45'
        : 'Between 32 and 113';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          batch.displayName,
          style: AppTextStyles.title,
        ),
        const SizedBox(height: 10),

        StockHint(stock: s.stock),

        const SizedBox(height: 16),

        AppTextField(
          label: 'Sample size *',
          controller: _size,
          hint: 'For example 50',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          errorText: s.errors.sampleSize,
          textInputAction: TextInputAction.next,
          onChanged: (v) => bloc.add(
            ExperimentFieldChanged(sampleSizeText: v),
          ),
        ),

        const SizedBox(height: 14),

        MediumSelector(
          selected: s.medium,
          onChanged: (m) => bloc.add(
            ExperimentFieldChanged(medium: m),
          ),
        ),

        const SizedBox(height: 14),

        AppTextField(
          label: 'Temperature ($tempSymbol) *',
          controller: _temperature,
          hint: tempHint,
          keyboardType:
          const TextInputType.numberWithOptions(
            decimal: true,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'[0-9.,]'),
            ),
          ],
          errorText: s.errors.temperature,
          textInputAction: TextInputAction.next,
          onChanged: (v) => bloc.add(
            ExperimentFieldChanged(
              temperatureText: v,
            ),
          ),
        ),

        const SizedBox(height: 14),

        DateField(
          label: 'Start date *',
          value: s.startDate,
          firstDate: batch.acquiredDate,
          lastDate: DateTime.now(),
          errorText: s.errors.startDate,
          onChanged: (d) => bloc.add(
            ExperimentFieldChanged(startDate: d),
          ),
        ),

        const SizedBox(height: 14),

        AppTextField(
          label: 'Notes',
          controller: _notes,
          maxLines: 3,
          onChanged: (v) => bloc.add(
            ExperimentFieldChanged(notes: v),
          ),
        ),

        const SizedBox(height: 24),

        AppButton(
          label: 'Start experiment',
          isLoading: s.isSaving,
          onPressed: () => bloc.add(
            const ExperimentStartPressed(),
          ),
        ),
      ],
    );
  }
}
