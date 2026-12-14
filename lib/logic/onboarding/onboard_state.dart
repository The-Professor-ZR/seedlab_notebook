
class OnboardingState {
  const OnboardingState({
    this.loaded = false,
    this.seen = false,
    this.page = 0,
    this.completed = false,
  });

  static const pageCount = 3;

  final bool loaded;
  final bool seen;
  final int page;
  final bool completed;

  bool get isLastPage => page >= pageCount - 1;

  OnboardingState copyWith({
    bool? loaded,
    bool? seen,
    int? page,
    bool? completed,
  }) {
    return OnboardingState(
      loaded: loaded ?? this.loaded,
      seen: seen ?? this.seen,
      page: page ?? this.page,
      completed: completed ?? this.completed,
    );
  }
}