part of 'experiments_bloc.dart';

enum ExperimentsStatus { loading, loaded, failure }

class ExperimentsState {
  const ExperimentsState({
    this.status = ExperimentsStatus.loading,
    this.all = const [],
    this.filter = ExperimentFilter.all,
    this.query = '',
    this.message,
  });

  final ExperimentsStatus status;
  final List<Experiment> all;
  final ExperimentFilter filter;
  final String query;
  final String? message;

  int get totalCount => all.length;

  int get runningCount =>
      all.where((e) => e.status == ExperimentStatus.running).length;

  int get completedCount =>
      all.where((e) => e.status == ExperimentStatus.completed).length;

  bool get isEmpty => all.isEmpty;

  bool get hasNoMatches =>
      status == ExperimentsStatus.loaded &&
          all.isNotEmpty &&
          active.isEmpty &&
          recent.isEmpty;

  List<Experiment> get _filtered {
    final q = query.trim().toLowerCase();
    return all.where((e) {
      if (q.isNotEmpty && !e.displayName.toLowerCase().contains(q)) {
        return false;
      }
      return switch (filter) {
        ExperimentFilter.all => true,
        ExperimentFilter.running => e.status == ExperimentStatus.running,
        ExperimentFilter.completed => e.status == ExperimentStatus.completed,
        ExperimentFilter.cancelled => e.status == ExperimentStatus.cancelled,
      };
    }).toList();
  }

  List<Experiment> get active =>
      _filtered.where((e) => e.status == ExperimentStatus.running).toList();

  List<Experiment> get recent {
    final list =
    _filtered.where((e) => e.status != ExperimentStatus.running).toList();
    list.sort((a, b) {
      final aDate = a.endDate ?? a.updatedAt;
      final bDate = b.endDate ?? b.updatedAt;
      return bDate.compareTo(aDate);
    });
    return list;
  }

  ExperimentsState copyWith({
    ExperimentsStatus? status,
    List<Experiment>? all,
    ExperimentFilter? filter,
    String? query,
    String? message,
  }) {
    return ExperimentsState(
      status: status ?? this.status,
      all: all ?? this.all,
      filter: filter ?? this.filter,
      query: query ?? this.query,
      message: message ?? this.message,
    );
  }
}