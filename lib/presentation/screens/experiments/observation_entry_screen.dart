import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../data/reoistory/observation_repo.dart';
import '../../../data/reoistory/photo_repo.dart';
import '../../../logic/observation_form/obervation_form_bloc.dart';
import '../../../logic/observation_form/obervation_form_event.dart';
import '../../../logic/observation_form/obervation_form_state.dart';
import '../../../logic/photo_backup/photo_backup_bloc.dart';
import '../../../logic/photo_backup/photo_backup_event.dart';
import '../../../service/permission_service.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/discard_guard.dart';
import '../../widgets/common/error_view.dart';
import '../../widgets/experiments/widgets/add_photo_section.dart';
import '../../widgets/photo/camera_permission_dialog.dart';
import '../batch/widgets/date_field.dart';

class ObservationEntryScreen extends StatelessWidget {
  const ObservationEntryScreen({
    super.key,
    required this.experimentId,
    this.observationId,
  });

  final String experimentId;
  final String? observationId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ObservationFormBloc(
        observationRepo: context.read<ObservationRepo>(),
        experimentRepo: context.read<ExperimentRepo>(),
        photoRepo: context.read<PhotoRepo>(),
      )..add(ObservationFormStarted(
        experimentId: experimentId,
        observationDate: AppDateUtils.fromKey(observationId),
      )),
      child: _ObservationView(
        experimentId: experimentId,
        observationId: observationId,
      ),
    );
  }
}

class _ObservationView extends StatelessWidget {
  const _ObservationView({
    required this.experimentId,
    required this.observationId,
  });

  final String experimentId;
  final String? observationId;

  Future<void> _askPermission(BuildContext context) async {
    final open = await showCameraPermissionDialog(context);
    if (open) await PermissionService().openSettings();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ObservationFormBloc, ObservationFormState>(
          listenWhen: (a, b) =>
          a.status != b.status && b.status == ObservationFormStatus.saved,
          listener: (context, state) {
            AppSnackbar.show(context, AppStrings.observationSaved);
            final backup = context.read<PhotoBackupBloc>();
            if (backup.state.enabled) backup.add(const BackupNowPressed());
            context.pop();
          },
        ),
        BlocListener<ObservationFormBloc, ObservationFormState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) =>
              AppSnackbar.show(context, state.message!, isError: true),
        ),
        BlocListener<ObservationFormBloc, ObservationFormState>(
          listenWhen: (a, b) => a.permissionTick != b.permissionTick,
          listener: (context, state) => _askPermission(context),
        ),
      ],
      child: BlocBuilder<ObservationFormBloc, ObservationFormState>(
        builder: (context, state) {
          final experiment = state.experiment;
          final title = experiment == null
              ? 'Observation'
              : '${experiment.displayName} | Day ${state.dayNumber}';

          return DiscardGuard(
            isDirty: state.isDirty &&
                state.status != ObservationFormStatus.saved,
            child: Scaffold(
              appBar: AppBar(title: Text(title)),
              body: switch (state.status) {
                ObservationFormStatus.loading =>
                const Center(child: CircularProgressIndicator()),
                ObservationFormStatus.loadFailed => ErrorView(
                  message: state.message ?? 'Could not load the experiment',
                  onRetry: () => context.read<ObservationFormBloc>().add(
                    ObservationFormStarted(
                      experimentId: experimentId,
                      observationDate:
                      AppDateUtils.fromKey(observationId),
                    ),
                  ),
                ),
                _ => _ObservationForm(state: state),
              },
            ),
          );
        },
      ),
    );
  }
}

class _ObservationForm extends StatefulWidget {
  const _ObservationForm({required this.state});

  final ObservationFormState state;

  @override
  State<_ObservationForm> createState() => _ObservationFormState();
}

class _ObservationFormState extends State<_ObservationForm> {
  late final TextEditingController _germinated;
  late final TextEditingController _failed;
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _germinated = TextEditingController(text: s.newGerminatedText);
    _failed = TextEditingController(text: s.failedText);
    _note = TextEditingController(text: s.note);
  }

  @override
  void dispose() {
    _germinated.dispose();
    _failed.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final bloc = context.read<ObservationFormBloc>();
    final experiment = s.experiment!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        DateField(
          label: 'Date',
          value: s.date,
          firstDate: experiment.startDate,
          lastDate: DateTime.now(),
          errorText: s.errors.date,
          onChanged: (d) => bloc.add(ObservationDateChanged(d)),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'New germinated',
                controller: _germinated,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                errorText: s.errors.germinated ?? s.errors.totals,
                textInputAction: TextInputAction.next,
                onChanged: (v) => bloc.add(ObservationGerminatedChanged(v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'Failed',
                controller: _failed,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                errorText: s.errors.failed,
                textInputAction: TextInputAction.next,
                onChanged: (v) => bloc.add(ObservationFailedChanged(v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                key: ValueKey('day-${s.dayNumber}'),
                label: 'Day number',
                initialValue: '${s.dayNumber}',
                readOnly: true,
                enabled: false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                key: ValueKey('left-${s.seedsLeftAfter}'),
                label: 'Seeds left after',
                initialValue: '${s.seedsLeftAfter}',
                readOnly: true,
                enabled: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Note',
          controller: _note,
          maxLines: 3,
          onChanged: (v) => bloc.add(ObservationNoteChanged(v)),
        ),
        const SizedBox(height: 14),
        AddPhotoSection(
          photos: s.photos,
          onAdd: (source) => bloc.add(ObservationPhotoRequested(source)),
          onRemove: (id) => bloc.add(ObservationPhotoRemoved(id)),
        ),
        if (s.willFinishExperiment) ...[
          const SizedBox(height: 12),
          Text(
            'All seeds will be accounted for. You can complete the '
                'experiment after saving.',
            style: AppTextStyles.caption,
          ),
        ],
        if (s.errors.entry != null) ...[
          const SizedBox(height: 12),
          Text(s.errors.entry!, style: AppTextStyles.error),
        ],
        const SizedBox(height: 20),
        AppButton(
          label: 'Save observation',
          isLoading: s.isSaving,
          onPressed: () => bloc.add(const ObservationSubmitted()),
        ),
      ],
    );
  }
}