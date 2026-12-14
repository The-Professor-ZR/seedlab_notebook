

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/app/theme/app_theme.dart';

import '../data/reoistory/auth_repo.dart';
import '../data/reoistory/batch_repo.dart';
import '../data/reoistory/comparison_repo.dart';
import '../data/reoistory/experiment_repo.dart';
import '../data/reoistory/observation_repo.dart';
import '../data/reoistory/photo_repo.dart';
import '../data/reoistory/settings_repo.dart';
import '../data/reoistory/species_repo.dart';
import '../logic/auth/auth_bloc.dart';
import '../logic/connectivity/connectivity_bloc.dart';
import '../logic/photo_backup/photo_backup_bloc.dart';
import '../logic/photo_backup/photo_backup_event.dart';
import '../logic/settings/settings_bloc.dart';
import '../logic/settings/settings_event.dart';
import '../presentation/widgets/common/offline_banner.dart';
import '../service/connectivity_service.dart';
import 'app_router.dart';

class SeedLabApp extends StatelessWidget {
  const SeedLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepo>(create: (_) => AuthRepo()),
        RepositoryProvider<BatchRepo>(create: (_) => BatchRepo()),
        RepositoryProvider<ExperimentRepo>(create: (_) => ExperimentRepo()),
        RepositoryProvider<ObservationRepo>(create: (_) => ObservationRepo()),
        RepositoryProvider<SpeciesRepo>(create: (_) => SpeciesRepo()),
        RepositoryProvider<PhotoRepo>(create: (_) => PhotoRepo()),
        RepositoryProvider<ComparisonRepo>(create: (_) => ComparisonRepo()),
        RepositoryProvider<SettingsRepo>(create: (_) => SettingsRepo()),
        RepositoryProvider<ConnectivityService>(
          create: (_) => ConnectivityService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(context.read<AuthRepo>())
              ..add(const AuthSessionChecked()),
          ),
          BlocProvider<ConnectivityBloc>(
            create: (context) =>
            ConnectivityBloc(context.read<ConnectivityService>())
              ..add(const ConnectivityStarted()),
          ),
          BlocProvider<SettingsBloc>(
            create: (context) => SettingsBloc(context.read<SettingsRepo>())
              ..add(const SettingsStarted()),
          ),
          BlocProvider<PhotoBackupBloc>(
            create: (context) => PhotoBackupBloc(
              context.read<PhotoRepo>(),
              context.read<SettingsRepo>(),
            )..add(const BackupStarted()),
          ),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter(context.read<AuthBloc>());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SeedLab Notebook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        return BlocBuilder<ConnectivityBloc, ConnectivityState>(
          buildWhen: (a, b) => a.isOnline != b.isOnline,
          builder: (context, state) {
            if (state.isOnline) return content;
            return Column(
              children: [
                const OfflineBanner(),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: content,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}