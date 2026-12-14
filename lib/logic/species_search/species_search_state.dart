
import '../../data/model/species.dart';

enum SpeciesSearchStatus {
  idle,
  loading,
  results,
  empty,
  failure,
  verifying,
  selected,
}

class SpeciesSearchState {
  const SpeciesSearchState({
    this.status = SpeciesSearchStatus.idle,
    this.query = '',
    this.results = const [],
    this.fromCache = false,
    this.message,
    this.messageTick = 0,
    this.selected,
  });

  final SpeciesSearchStatus status;
  final String query;
  final List<Species> results;
  final bool fromCache;
  final String? message;
  final int messageTick;
  final Species? selected;

  bool get isLoading => status == SpeciesSearchStatus.loading;

  bool get isVerifying => status == SpeciesSearchStatus.verifying;

  SpeciesSearchState copyWith({
    SpeciesSearchStatus? status,
    String? query,
    List<Species>? results,
    bool? fromCache,
    String? message,
    int? messageTick,
    Species? selected,
  }) {
    return SpeciesSearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      fromCache: fromCache ?? this.fromCache,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
      selected: selected ?? this.selected,
    );
  }
}