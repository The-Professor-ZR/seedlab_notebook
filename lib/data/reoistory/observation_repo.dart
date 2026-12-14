import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:seedlab_notebook/data/reoistory/photo_repo.dart';

import '../../core/calculations/germination_calculator.dart';
import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/date_utils.dart';
import '../../core/validators/observation validator.dart';
import '../model/app_user.dart';
import '../model/experiment.dart';
import '../model/observation.dart';
import '../model/observation_photo.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';


class ObservationRepo {
  ObservationRepo({
    AuthSource? auth,
    FirestoreSource? firestore,
    PhotoRepo? photos,
  })  : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource(),
        _photos = photos ?? PhotoRepo();

  final AuthSource _auth;
  final FirestoreSource _firestore;
  final PhotoRepo _photos;

  Stream<List<Observation>> watchObservations(String experimentId) {
    final uid = _auth.requireUid();
    return _firestore
        .observations(uid, experimentId)
        .orderBy('date')
        .snapshots()
        .map((s) => s.docs.map((d) => Observation.fromMap(d.data())).toList())
        .handleError(_rethrow);
  }

  Future<List<Observation>> getObservations(String experimentId) async {
    try {
      final uid = _auth.requireUid();
      return await _load(uid, experimentId);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<Observation> save({
    required String experimentId,
    required DateTime date,
    required int newGerminated,
    required int failed,
    String note = '',
    List<ObservationPhoto> photos = const [],
    DateTime? originalDate,
  }) async {
    try {
      final uid = _auth.requireUid();
      final experiment = await _loadExperiment(uid, experimentId);
      _ensureRunning(experiment);

      final existing = await _load(uid, experimentId);
      final others = existing
          .where((o) =>
      originalDate == null ||
          !AppDateUtils.isSameDay(o.date, originalDate))
          .toList();

      final dateError = ObservationValidators.date(
        date,
        startDate: experiment.startDate,
        existingDates: existing.map((o) => o.date).toSet(),
        editingDate: originalDate,
      );
      if (dateError != null) throw ValidationFailure(dateError);

      final otherCounts = _counts(experiment, others);
      final seedsLeftBefore = GerminationCalculator.seedsLeft(
        sampleSize: experiment.sampleSize,
        totalGerminated: GerminationCalculator.totalGerminated(otherCounts),
        totalFailed: GerminationCalculator.totalFailed(otherCounts),
      );
      final totalsError = ObservationValidators.totals(
        newGerminated: newGerminated,
        failed: failed,
        seedsLeftBefore: seedsLeftBefore,
      );
      if (totalsError != null) throw RuleFailure(totalsError);

      final entryError = ObservationValidators.atLeastOneEntry(
        newGerminated: newGerminated,
        failed: failed,
        hasNote: note.trim().isNotEmpty,
        hasPhoto: photos.isNotEmpty,
      );
      if (entryError != null) throw ValidationFailure(entryError);

      final previous = originalDate == null
          ? null
          : existing
          .where((o) => AppDateUtils.isSameDay(o.date, originalDate))
          .firstOrNull;

      final now = DateTime.now();
      final observation = Observation(
        date: date,
        newGerminated: newGerminated,
        failed: failed,
        note: note.trim(),
        photos: photos,
        createdAt: previous?.createdAt ?? now,
        updatedAt: now,
      );

      final collection = _firestore.observations(uid, experimentId);
      final writes = _firestore.writeBatch();
      if (previous != null && !AppDateUtils.isSameDay(previous.date, date)) {
        writes.delete(collection.doc(previous.id));
      }
      writes.set(collection.doc(observation.id), observation.toMap());
      writes.update(
        _firestore.experiments(uid).doc(experimentId),
        _totalsMap(experiment, [...others, observation], now),
      );
      await _firestore.commit(writes);

      if (previous != null) {
        final keptIds = photos.map((p) => p.id).toSet();
        final removed =
        previous.photos.where((p) => !keptIds.contains(p.id)).toList();
        if (removed.isNotEmpty) await _photos.deleteFiles(removed);
      }
      return observation;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> delete({
    required String experimentId,
    required DateTime date,
  }) async {
    try {
      final uid = _auth.requireUid();
      final experiment = await _loadExperiment(uid, experimentId);
      _ensureRunning(experiment);

      final existing = await _load(uid, experimentId);
      final target = existing
          .where((o) => AppDateUtils.isSameDay(o.date, date))
          .firstOrNull;
      if (target == null) throw const NotFoundFailure();

      final others = existing.where((o) => o.id != target.id).toList();
      final writes = _firestore.writeBatch();
      writes.delete(_firestore.observations(uid, experimentId).doc(target.id));
      writes.update(
        _firestore.experiments(uid).doc(experimentId),
        _totalsMap(experiment, others, DateTime.now()),
      );
      await _firestore.commit(writes);
      await _photos.deleteFiles(target.photos);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<List<Observation>> _load(String uid, String experimentId) async {
    final snap =
    await _firestore.observations(uid, experimentId).orderBy('date').get();
    return snap.docs.map((d) => Observation.fromMap(d.data())).toList();
  }

  Future<Experiment> _loadExperiment(String uid, String experimentId) async {
    final snap = await _firestore.experiments(uid).doc(experimentId).get();
    if (!snap.exists) throw const NotFoundFailure('Experiment not found');
    return Experiment.fromMap(snap.id, snap.data()!);
  }

  void _ensureRunning(Experiment experiment) {
    if (experiment.status != ExperimentStatus.running) {
      throw const RuleFailure('Reopen the experiment to change observations');
    }
  }

  List<ObservationCount> _counts(
      Experiment experiment,
      List<Observation> list,
      ) {
    return list
        .map((o) => ObservationCount(
      dayNumber: GerminationCalculator.dayNumber(
        experiment.startDate,
        o.date,
      ),
      newGerminated: o.newGerminated,
      failed: o.failed,
    ))
        .toList();
  }

  Map<String, dynamic> _totalsMap(
      Experiment experiment,
      List<Observation> list,
      DateTime now,
      ) {
    final result = GerminationCalculator.calculate(
      sampleSize: experiment.sampleSize,
      observations: _counts(experiment, list),
    );
    final dates = list.map((o) => o.date).toList()..sort();
    return {
      'totalGerminated': result.totalGerminated,
      'totalFailed': result.totalFailed,
      'germinationPercent': result.germinationPercent,
      'meanGerminationDays': result.meanGerminationDays,
      'lastObservationDate':
      dates.isEmpty ? null : AppDateUtils.toKey(dates.last),
      'updatedAt': Timestamp.fromDate(now),
    };
  }
}

Never _rethrow(Object error, StackTrace stackTrace) {
  throw ErrorMapper.map(error);
}