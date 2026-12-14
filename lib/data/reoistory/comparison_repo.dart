import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../core/constants/app_constants.dart';
import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../model/app_user.dart';
import '../model/comparison_result.dart';
import '../model/experiment.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';


class ComparisonRepo {
  ComparisonRepo({AuthSource? auth, FirestoreSource? firestore})
      : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource();

  final AuthSource _auth;
  final FirestoreSource _firestore;

  Future<List<String>> speciesWithCompleted() async {
    final experiments = await _completed();
    final names = experiments.map((e) => e.species).toSet().toList();
    names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return names;
  }

  Future<List<Experiment>> completedFor(String species) async {
    final list = await _completed(species: species);
    list.sort((a, b) {
      final aDate = a.endDate ?? a.updatedAt;
      final bDate = b.endDate ?? b.updatedAt;
      return bDate.compareTo(aDate);
    });
    return list;
  }

  List<Experiment> latestPerBatch(List<Experiment> experiments) {
    final seen = <String>{};
    final result = <Experiment>[];
    for (final experiment in experiments) {
      if (seen.add(experiment.batchId)) result.add(experiment);
    }
    return result;
  }

  ComparisonResult compare({
    required String species,
    required List<Experiment> experiments,
  }) {
    if (experiments.length < AppConstants.minCompareBatches ||
        experiments.length > AppConstants.maxCompareBatches) {
      throw const RuleFailure('Pick 2 to 4 batches of the same plant');
    }
    if (experiments.any((e) => e.species != species)) {
      throw const RuleFailure('Only batches of the same plant can be compared');
    }
    if (experiments.any((e) => e.status != ExperimentStatus.completed)) {
      throw const RuleFailure('Only completed experiments can be compared');
    }
    if (experiments.map((e) => e.batchId).toSet().length !=
        experiments.length) {
      throw const RuleFailure('Pick experiments from different batches');
    }
    return ComparisonResult.build(species: species, experiments: experiments);
  }

  Future<List<Experiment>> _completed({String? species}) async {
    try {
      final uid = _auth.requireUid();
      var query = _firestore
          .experiments(uid)
          .where('status', isEqualTo: ExperimentStatus.completed.name);
      if (species != null) {
        query = query.where('species', isEqualTo: species);
      }
      final snap = await query.get();
      return snap.docs.map((d) => Experiment.fromMap(d.id, d.data())).toList();
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }
}