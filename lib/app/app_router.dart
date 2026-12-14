import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../logic/auth/auth_bloc.dart';
import '../presentation/screens/auth/forgot_password_screen.dart';
import '../presentation/screens/auth/login_screens.dart';
import '../presentation/screens/auth/signup_screen.dart';
import '../presentation/screens/batch/add_edit_batch_screen.dart';
import '../presentation/screens/batch/batch_detail_screen.dart';
import '../presentation/screens/batch/plant_search_screen.dart';
import '../presentation/screens/comparison/batch_comparison_screen.dart';
import '../presentation/screens/experiments/experiment_dashboard_screen.dart';
import '../presentation/screens/experiments/experiments_list_screen.dart';
import '../presentation/screens/experiments/new_experiment_screen.dart';
import '../presentation/screens/experiments/observation_entry_screen.dart';
import '../presentation/screens/library/seed_library_screen.dart';
import '../presentation/screens/photo/photo_timeline_screen.dart';
import '../presentation/screens/photo/photo_viewer_screen.dart';
import '../presentation/screens/reports/export_report_screen.dart';
import '../presentation/screens/settings/settings_screen.dart';
import '../presentation/screens/splash/onboarding_screens.dart';
import 'shell_scaffold.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
GlobalKey<NavigatorState>(debugLabel: 'root');

bool onboardingSeenAtStart = true;

class AppRoutes {
  AppRoutes._();

  static const start = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  static const library = '/library';
  static const addBatch = '/library/add';
  static const plantSearch = '/library/plant-search';
  static String batchDetail(String batchId) => '/library/batch/$batchId';
  static String editBatch(String batchId) => '/library/batch/$batchId/edit';
  static String newExperiment(String batchId) =>
      '/library/batch/$batchId/new-experiment';

  static const experiments = '/experiments';
  static String experimentDashboard(String id) => '/experiments/$id';
  static String newObservation(String id) => '/experiments/$id/observation';
  static String editObservation(String id, String observationId) =>
      '/experiments/$id/observation/$observationId';
  static String photoTimeline(String id) => '/experiments/$id/photos';
  static String photoViewer(String id, String photoId) =>
      '/experiments/$id/photos/$photoId';
  static String exportReport(String id) => '/experiments/$id/report';

  static const compare = '/compare';
  static const settings = '/settings';

  static const publicRoutes = <String>{
    start,
    onboarding,
    login,
    signUp,
    forgotPassword,
  };

  static const authOnlyEntryRoutes = <String>{
    start,
    login,
    signUp,
    forgotPassword,
  };
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    debugLogDiagnostics: true,
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.start,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final auth = authBloc.state;

      if (auth is AuthInitial || auth is AuthLoading) {
        return AppRoutes.publicRoutes.contains(location)
            ? null
            : AppRoutes.start;
      }

      if (auth is Authenticated) {
        return AppRoutes.authOnlyEntryRoutes.contains(location)
            ? AppRoutes.library
            : null;
      }

      if (location == AppRoutes.start) {
        return onboardingSeenAtStart ? AppRoutes.login : AppRoutes.onboarding;
      }
      if (!AppRoutes.publicRoutes.contains(location)) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.start,
        builder: (context, state) => const Scaffold(
          backgroundColor: Color(0xFFF6F4F0),
          body: SizedBox.expand(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) => const SeedLibraryScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const AddEditBatchScreen(),
                  ),
                  GoRoute(
                    path: 'plant-search',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const PlantSearchScreen(),
                  ),
                  GoRoute(
                    path: 'batch/:batchId',
                    builder: (context, state) => BatchDetailScreen(
                      batchId: state.pathParameters['batchId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => AddEditBatchScreen(
                          batchId: state.pathParameters['batchId'],
                        ),
                      ),
                      GoRoute(
                        path: 'new-experiment',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => NewExperimentScreen(
                          batchId: state.pathParameters['batchId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.experiments,
                builder: (context, state) => const ExperimentsListScreen(),
                routes: [
                  GoRoute(
                    path: ':experimentId',
                    builder: (context, state) => ExperimentDashboardScreen(
                      experimentId: state.pathParameters['experimentId']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'observation',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => ObservationEntryScreen(
                          experimentId: state.pathParameters['experimentId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: ':observationId',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => ObservationEntryScreen(
                              experimentId:
                              state.pathParameters['experimentId']!,
                              observationId:
                              state.pathParameters['observationId'],
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'photos',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => PhotoTimelineScreen(
                          experimentId: state.pathParameters['experimentId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: ':photoId',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => PhotoViewerScreen(
                              experimentId:
                              state.pathParameters['experimentId']!,
                              photoId: state.pathParameters['photoId']!,
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'report',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => ExportReportScreen(
                          experimentId: state.pathParameters['experimentId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.compare,
                builder: (context, state) => const BatchComparisonScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Page not found'),
              const SizedBox(height: 12),
              SelectableText('Location: ${state.uri}'),
              const SizedBox(height: 8),
              SelectableText('Error: ${state.error}'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.library),
                child: const Text('Go to Library'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}