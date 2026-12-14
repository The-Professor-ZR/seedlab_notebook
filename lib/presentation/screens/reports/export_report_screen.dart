import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:seedlab_notebook/presentation/screens/reports/widgets/report_action.dart';
import 'package:seedlab_notebook/presentation/screens/reports/widgets/report_view_card.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/strings.dart';
import '../../../data/reoistory/experiment_repo.dart';
import '../../../data/reoistory/observation_repo.dart';
import '../../../logic/reports/reports_bloc.dart';
import '../../../logic/reports/reports_event.dart';
import '../../../logic/reports/reports_state.dart';
import '../../../service/report_pdf_service.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/error_view.dart';

class ExportReportScreen extends StatelessWidget {
  const ExportReportScreen({super.key, required this.experimentId});

  final String experimentId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReportBloc(
        experimentRepo: context.read<ExperimentRepo>(),
        observationRepo: context.read<ObservationRepo>(),
        pdfService: ReportPdfService(),
      )..add(ReportStarted(experimentId)),
      child: _ReportView(experimentId: experimentId),
    );
  }
}

class _ReportView extends StatelessWidget {
  const _ReportView({required this.experimentId});

  final String experimentId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ReportBloc, ReportState>(
          listenWhen: (a, b) =>
          a.messageTick != b.messageTick && b.message != null,
          listener: (context, state) => AppSnackbar.show(
            context,
            state.message!,
            isError: true,
            actionLabel: 'Retry',
            onAction: () =>
                context.read<ReportBloc>().add(const ReportGeneratePressed()),
          ),
        ),
        BlocListener<ReportBloc, ReportState>(
          listenWhen: (a, b) =>
          a.status != b.status && b.status == ReportStatus.done,
          listener: (context, state) =>
              AppSnackbar.show(context, 'Report ready'),
        ),
      ],
      child: BlocBuilder<ReportBloc, ReportState>(
        builder: (context, state) {
          final bloc = context.read<ReportBloc>();
          final experiment = state.experiment;

          return Scaffold(
            appBar: AppBar(title: const Text('Export Report')),
            body: switch (state.status) {
              ReportStatus.loading =>
              const Center(child: CircularProgressIndicator()),
              ReportStatus.loadFailed => ErrorView(
                message: state.message ?? 'Could not load the experiment',
                onRetry: () => bloc.add(ReportStarted(experimentId)),
              ),
              _ => ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  ReportPreviewCard(title: experiment?.displayName ?? ''),
                  const SizedBox(height: 20),
                  ReportOptions(
                    includePhotos: state.includePhotos,
                    includeChart: state.includeChart,
                    onPhotosChanged: (v) =>
                        bloc.add(ReportOptionsChanged(includePhotos: v)),
                    onChartChanged: (v) =>
                        bloc.add(ReportOptionsChanged(includeChart: v)),
                  ),
                  const SizedBox(height: 12),
                  if (state.includePhotos)
                    Text(
                      AppStrings.photosInReport(state.photoCount),
                      style: AppTextStyles.bodyMuted,
                    ),
                  const SizedBox(height: 20),
                  if (state.isGenerating) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: state.progress,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  AppButton(
                    label: 'Generate report',
                    icon: Icons.picture_as_pdf_outlined,
                    isLoading: state.isGenerating,
                    onPressed: () =>
                        bloc.add(const ReportGeneratePressed()),
                  ),
                ],
              ),
            },
          );
        },
      ),
    );
  }
}