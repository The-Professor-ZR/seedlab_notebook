part of 'comparison_bloc.dart';

enum ComparisonStatus { loading, ready, failure }

class ComparisonState {
  const ComparisonState({
    this.status = ComparisonStatus.loading,
    this.speciesOptions = const [],
    this.selectedSpecies,
    this.available = const [],
    this.selected = const [],
    this.result,
    this.isLoadingPlant = false,
    this.message,
    this.messageTick = 0,
  });

  final ComparisonStatus status;
  final List<String> speciesOptions;
  final String? selectedSpecies;
  final List<Experiment> available;
  final List<Experiment> selected;
  final ComparisonResult? result;
  final bool isLoadingPlant;
  final String? message;
  final int messageTick;

  bool get hasNoCompleted =>
      status == ComparisonStatus.ready && speciesOptions.isEmpty;

  bool get notEnoughForPlant =>
      selectedSpecies != null &&
          !isLoadingPlant &&
          available.map((e) => e.batchId).toSet().length <
              AppConstants.minCompareBatches;

  bool get canAddMore =>
      selected.length < AppConstants.maxCompareBatches &&
          available.any((e) => !selected.contains(e));

  List<Experiment> get addable =>
      available.where((e) => !selected.contains(e)).toList();

  ComparisonState copyWith({
    ComparisonStatus? status,
    List<String>? speciesOptions,
    String? selectedSpecies,
    List<Experiment>? available,
    List<Experiment>? selected,
    ComparisonResult? result,
    bool clearResult = false,
    bool? isLoadingPlant,
    String? message,
    int? messageTick,
  }) {
    return ComparisonState(
      status: status ?? this.status,
      speciesOptions: speciesOptions ?? this.speciesOptions,
      selectedSpecies: selectedSpecies ?? this.selectedSpecies,
      available: available ?? this.available,
      selected: selected ?? this.selected,
      result: clearResult ? null : (result ?? this.result),
      isLoadingPlant: isLoadingPlant ?? this.isLoadingPlant,
      message: message ?? this.message,
      messageTick: messageTick ?? this.messageTick,
    );
  }
}