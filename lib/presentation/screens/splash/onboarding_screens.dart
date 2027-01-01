import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:seedlab_notebook/presentation/screens/splash/page_dot.dart';

import '../../../app/app_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../data/reoistory/settings_repo.dart';
import '../../../logic/onboarding/onboard_bloc.dart';
import '../../../logic/onboarding/onboard_event.dart';
import '../../../logic/onboarding/onboard_state.dart';
import '../../widgets/common/app_button.dart';
import 'onboarding_card.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OnboardingBloc(context.read<SettingsRepo>()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final PageController _controller = PageController();

  static const _pages = [
    (
    icon: Icons.inventory_2_outlined,
    tag: 'YOUR SEED LIBRARY',
    title: 'Keep every batch together',
    body:
    'Record the plant, source, date, storage and stock for every batch you save or buy.',
    ),
    (
    icon: Icons.science_outlined,
    tag: 'CLEAR EXPERIMENTS',
    title: 'Test seeds the same way',
    body:
    'Track sample size, medium, temperature and dated germination counts in one place.',
    ),
    (
    icon: Icons.swap_vert,
    tag: 'USEFUL RESULTS',
    title: 'Compare what you recorded',
    body:
    'See germination percentage and average days, then compare batches of the same plant.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(OnboardingState state) {
    if (state.isLastPage) {
      context.read<OnboardingBloc>().add(const OnboardingFinished());
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listenWhen: (a, b) => !a.completed && b.completed,
      listener: (context, state) {
        onboardingSeenAtStart = true;
        context.go(AppRoutes.login);
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.primaryLight,
          body: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8, top: 4),
                    child: TextButton(
                      onPressed: () => context
                          .read<OnboardingBloc>()
                          .add(const OnboardingSkipped()),
                      child: const Text('Skip'),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (page) => context
                        .read<OnboardingBloc>()
                        .add(OnboardingPageChanged(page)),
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return OnboardingCard(
                        icon: page.icon,
                        tag: page.tag,
                        title: page.title,
                        body: page.body,
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: Column(
                    children: [
                      PageDots(count: _pages.length, index: state.page),
                      const SizedBox(height: 16),
                      AppButton(
                        label: state.isLastPage ? 'Get started' : 'Next',
                        onPressed: () => _next(state),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}