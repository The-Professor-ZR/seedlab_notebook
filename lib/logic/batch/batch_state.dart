
import '../../core/constants/enums.dart';
import '../../data/model/batch.dart';

enum BatchesStatus { loading, loaded, failure }

class BatchesState {
  const BatchesState({
    this.status = BatchesStatus.loading,
    this.batches = const [],
    this.query = '',
    this.filter = BatchFilter.all,
    this.message,
  });

  final BatchesStatus status;
  final List<Batch> batches;
  final String query;
  final BatchFilter filter;
  final String? message;

  List<Batch> get _active => batches.where((b) => !b.archived).toList();

  int get activeCount => _active.length;

  int get totalSeeds =>
      _active.fold<int>(0, (sum, b) => sum + (b.quantityOnHand ?? 0));

  bool get isLibraryEmpty => batches.isEmpty;

  bool get hasNoMatches =>
      status == BatchesStatus.loaded && batches.isNotEmpty && visible.isEmpty;

  List<Batch> get visible {
    final q = query.trim().toLowerCase();
    return batches.where((b) {
      final matchesFilter = switch (filter) {
        BatchFilter.all => !b.archived,
        BatchFilter.fridge =>
        !b.archived && b.storageCondition == StorageCondition.fridge,
        BatchFilter.shelf => !b.archived &&
            (b.storageCondition == StorageCondition.room ||
                b.storageCondition == StorageCondition.coolCupboard),
        BatchFilter.archived => b.archived,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return b.species.toLowerCase().contains(q) ||
          b.variety.toLowerCase().contains(q) ||
          b.source.toLowerCase().contains(q) ||
          b.storageCondition.label.toLowerCase().contains(q);
    }).toList();
  }

  BatchesState copyWith({
    BatchesStatus? status,
    List<Batch>? batches,
    String? query,
    BatchFilter? filter,
    String? message,
  }) {
    return BatchesState(
      status: status ?? this.status,
      batches: batches ?? this.batches,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      message: message ?? this.message,
    );
  }
}