import 'package:flutter/foundation.dart' show listEquals;

import '../../core/calculations/seed_age.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/enums.dart';
import 'experiment.dart';

class ComparisonEntry {
  const ComparisonEntry(this.experiment);

  final Experiment experiment;

  int get seedAgeDays => SeedAge.days(
    from: experiment.acquiredDate,
    to: experiment.startDate,
  );

  String get seedAgeLabel => SeedAge.label(
    acquiredDate: experiment.acquiredDate,
    asOf: experiment.startDate,
    isCollected: experiment.acquiredType == AcquiredType.collected,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ComparisonEntry && other.experiment == experiment;

  @override
  int get hashCode => experiment.hashCode;
}

class ComparisonResult {
  const ComparisonResult({
    required this.species,
    required this.entries,
    required this.differences,
  });

  final String species;
  final List<ComparisonEntry> entries;
  final List<String> differences;

  bool get hasWarning => differences.isNotEmpty;

  String get warningMessage {
    if (differences.isEmpty) return '';
    final joined = differences.length == 1
        ? differences.first
        : '${differences.sublist(0, differences.length - 1).join(', ')} '
        'and ${differences.last}';
    return '$joined differ between these experiments.';
  }

  factory ComparisonResult.build({
    required String species,
    required List<Experiment> experiments,
  }) {
    final differences = <String>[];

    if (experiments.map((e) => e.temperatureC).toSet().length > 1) {
      differences.add('Temperature');
    }
    if (experiments.map((e) => e.medium).toSet().length > 1) {
      differences.add('Medium');
    }

    final sizes = experiments.map((e) => e.sampleSize).toList();
    if (sizes.isNotEmpty) {
      final smallest = sizes.reduce((a, b) => a < b ? a : b);
      final largest = sizes.reduce((a, b) => a > b ? a : b);
      if (largest > 0 &&
          smallest / largest < AppConstants.similarSampleRatio) {
        differences.add('Sample size');
      }
    }

    return ComparisonResult(
      species: species,
      entries: experiments.map(ComparisonEntry.new).toList(),
      differences: differences,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ComparisonResult &&
              other.species == species &&
              listEquals(other.entries, entries) &&
              listEquals(other.differences, differences);

  @override
  int get hashCode => Object.hash(
    species,
    Object.hashAll(entries),
    Object.hashAll(differences),
  );
}