import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/bought_collected_toggle.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/date_field.dart';
import 'package:seedlab_notebook/presentation/screens/batch/widgets/storage_chip.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../data/model/species.dart';
import '../../../data/reoistory/batch_repo.dart';
import '../../../logic/batch_form/batch_form_bloc.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/discard_guard.dart';
import '../../widgets/common/error_view.dart';

class AddEditBatchScreen extends StatelessWidget {
  const AddEditBatchScreen({super.key, this.batchId});

  final String? batchId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BatchFormBloc(context.read<BatchRepo>())
        ..add(BatchFormStarted(batchId: batchId)),
      child: _BatchFormView(batchId: batchId),
    );
  }
}

class _BatchFormView extends StatelessWidget {
  const _BatchFormView({required this.batchId});

  final String? batchId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BatchFormBloc, BatchFormState>(
          listenWhen: (a, b) =>
          a.status != b.status && b.status == BatchFormStatus.saved,
          listener: (context, state) {
            AppSnackbar.show(context, AppStrings.batchSaved);
            context.pop();
          },
        ),
        BlocListener<BatchFormBloc, BatchFormState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) =>
              AppSnackbar.show(context, state.message!, isError: true),
        ),
      ],
      child: BlocBuilder<BatchFormBloc, BatchFormState>(
        builder: (context, state) {
          return DiscardGuard(
            isDirty: state.isDirty && state.status != BatchFormStatus.saved,
            child: Scaffold(
              appBar: AppBar(
                title: Text(state.isEditing ? 'Edit Batch' : 'Add Batch'),
              ),
              body: switch (state.status) {
                BatchFormStatus.loading =>
                const Center(child: CircularProgressIndicator()),
                BatchFormStatus.loadFailed => ErrorView(
                  message: state.message ?? 'Could not load the batch',
                  onRetry: () => context
                      .read<BatchFormBloc>()
                      .add(BatchFormStarted(batchId: batchId)),
                ),
                _ => _BatchForm(state: state),
              },
            ),
          );
        },
      ),
    );
  }
}

class _BatchForm extends StatefulWidget {
  const _BatchForm({required this.state});

  final BatchFormState state;

  @override
  State<_BatchForm> createState() => _BatchFormState();
}

class _BatchFormState extends State<_BatchForm> {
  late final TextEditingController _variety;
  late final TextEditingController _source;
  late final TextEditingController _notes;
  late final TextEditingController _quantity;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    _variety = TextEditingController(text: s.variety);
    _source = TextEditingController(text: s.source);
    _notes = TextEditingController(text: s.storageNotes);
    _quantity = TextEditingController(text: s.quantityText);
  }

  @override
  void dispose() {
    _variety.dispose();
    _source.dispose();
    _notes.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _pickPlant() async {
    final species = await context.push<Species>(AppRoutes.plantSearch);
    if (species != null && mounted) {
      context.read<BatchFormBloc>().add(BatchPlantSelected(species));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final bloc = context.read<BatchFormBloc>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Add the details from your seed packet or collection notes.',
          style: AppTextStyles.bodyMuted,
        ),
        const SizedBox(height: 16),
        AppTextField(
          key: ValueKey('species-${s.species}'),
          label: 'Plant *',
          initialValue: s.species,
          hint: 'Search or enter a plant',
          readOnly: true,
          prefixIcon: Icons.search,
          suffixIcon: const Icon(Icons.chevron_right),
          errorText: s.errors.species,
          helperText:
          s.hasSpecies && !s.verified ? AppStrings.notChecked : null,
          onTap: _pickPlant,
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'Type',
                controller: _variety,
                errorText: s.errors.variety,
                textInputAction: TextInputAction.next,
                onChanged: (v) => bloc.add(BatchFieldChanged(variety: v)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'Source',
                controller: _source,
                errorText: s.errors.source,
                textInputAction: TextInputAction.next,
                onChanged: (v) => bloc.add(BatchFieldChanged(source: v)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        BoughtCollectedToggle(
          value: s.acquiredType,
          onChanged: (t) => bloc.add(BatchFieldChanged(acquiredType: t)),
        ),
        const SizedBox(height: 14),
        DateField(
          label: 'Date got *',
          value: s.acquiredDate,
          lastDate: DateTime.now(),
          errorText: s.errors.date,
          onChanged: (d) => bloc.add(BatchFieldChanged(acquiredDate: d)),
        ),
        const SizedBox(height: 14),
        StorageChips(
          selected: s.storage,
          errorText: s.errors.storage,
          onChanged: (c) => bloc.add(BatchFieldChanged(storage: c)),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Notes',
          controller: _notes,
          maxLines: 3,
          hint: 'Container, damp air, anything useful',
          onChanged: (v) => bloc.add(BatchFieldChanged(storageNotes: v)),
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: 'Seeds in stock',
          controller: _quantity,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          errorText: s.errors.quantity,
          onChanged: (v) => bloc.add(BatchFieldChanged(quantityText: v)),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Save batch',
          isLoading: s.isSaving,
          onPressed: () => bloc.add(const BatchFormSubmitted()),
        ),
      ],
    );
  }
}