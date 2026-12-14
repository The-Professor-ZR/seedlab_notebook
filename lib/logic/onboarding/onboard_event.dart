
sealed class OnboardingEvent {
  const OnboardingEvent();
}

final class OnboardingStarted extends OnboardingEvent {
  const OnboardingStarted();
}

final class OnboardingPageChanged extends OnboardingEvent {
  const OnboardingPageChanged(this.page);

  final int page;
}

final class OnboardingSkipped extends OnboardingEvent {
  const OnboardingSkipped();
}

final class OnboardingFinished extends OnboardingEvent {
  const OnboardingFinished();
}