part of 'species_search_bloc.dart';

sealed class SpeciesSearchEvent {
  const SpeciesSearchEvent();
}

final class SpeciesQueryChanged extends SpeciesSearchEvent {
  const SpeciesQueryChanged(this.query);

  final String query;
}

final class SpeciesRetryPressed extends SpeciesSearchEvent {
  const SpeciesRetryPressed();
}

final class SpeciesManualNameEntered extends SpeciesSearchEvent {
  const SpeciesManualNameEntered(this.name);

  final String name;
}