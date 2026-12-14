import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/constants/strings.dart';
import '../../../../data/model/experiment.dart';
import '../../../widgets/experiments/experiment_card.dart';
import '../../../widgets/experiments/recent_experiment_tile.dart';

class BatchExperimentsList extends StatelessWidget {
  const BatchExperimentsList({
    super.key,
    required this.experiments,
    required this.onTap,
  });

  final List<Experiment> experiments;
  final ValueChanged<Experiment> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Experiments', style: AppTextStyles.subtitle),
        const SizedBox(height: 8),
        if (experiments.isEmpty)
          Text(
            '${AppStrings.noExperimentsTitle}. '
                '${AppStrings.noExperimentsAction}.',
            style: AppTextStyles.bodyMuted,
          )
        else
          for (final e in experiments)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: e.status == ExperimentStatus.running
                  ? ExperimentCard(experiment: e, onTap: () => onTap(e))
                  : RecentExperimentTile(experiment: e, onTap: () => onTap(e)),
            ),
      ],
    );
  }
}