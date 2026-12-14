
import '../../core/constants/enums.dart';

sealed class BatchesEvent {
  const BatchesEvent();
}

final class BatchesStarted extends BatchesEvent {
  const BatchesStarted();
}

final class BatchesSearchChanged extends BatchesEvent {
  const BatchesSearchChanged(this.query);

  final String query;
}

final class BatchesFilterChanged extends BatchesEvent {
  const BatchesFilterChanged(this.filter);

  final BatchFilter filter;
}