import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import '../../data/reoistory/settings_repo.dart';
import 'onboard_event.dart';
import 'onboard_state.dart';


class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._settings) : super(const OnboardingState()) {
    on<OnboardingStarted>(_onStarted);
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingSkipped>(_onFinish);
    on<OnboardingFinished>(_onFinish);
  }

  final SettingsRepo _settings;

  Future<void> _onStarted(
      OnboardingStarted event,
      Emitter<OnboardingState> emit,
      ) async {
    final seen = await _settings.isOnboardingSeen();
    emit(state.copyWith(loaded: true, seen: seen));
  }

  void _onPageChanged(
      OnboardingPageChanged event,
      Emitter<OnboardingState> emit,
      ) {
    emit(state.copyWith(page: event.page));
  }

  Future<void> _onFinish(
      OnboardingEvent event,
      Emitter<OnboardingState> emit,
      ) async {
    try {
      await _settings.markOnboardingSeen();
    } catch (_) {}
    emit(state.copyWith(seen: true, completed: true));
  }
}