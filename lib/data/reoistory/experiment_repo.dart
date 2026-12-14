import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:seedlab_notebook/data/reoistory/photo_repo.dart';

import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/date_utils.dart';
import '../../core/validators/experiments_validator.dart';
import '../model/app_user.dart';
import '../model/batch.dart';
import '../model/experiment.dart';
import '../model/observation.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';

class ExperimentRepo {
  ExperimentRepo({
    AuthSource? auth,
    FirestoreSource? firestore,
    PhotoRepo? photos,
  })  : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource(),
        _photos = photos ?? PhotoRepo();

  final AuthSource _auth;
  final FirestoreSource _firestore;
  final PhotoRepo _photos;

  Stream<List<Experiment>> watchAll() {
    final uid = _auth.requireUid();
    return _firestore
        .experiments(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
        s.docs.map((d) => Experiment.fromMap(d.id, d.data())).toList())
        .handleError(_rethrow);
  }

  Stream<Experiment?> watchOne(String id) {
    final uid = _auth.requireUid();
    return _firestore
        .experiments(uid)
        .doc(id)
        .snapshots()
        .map((s) => s.exists ? Experiment.fromMap(s.id, s.data()!) : null)
        .handleError(_rethrow);
  }

  Stream<List<Experiment>> watchForBatch(String batchId) {
    final uid = _auth.requireUid();
    return _firestore
        .experiments(uid)
        .where('batchId', isEqualTo: batchId)
        .snapshots()
        .map((s) {
      final list =
      s.docs.map((d) => Experiment.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }).handleError(_rethrow);
  }

  Future<Experiment?> getExperiment(String id) async {
    try {
      final uid = _auth.requireUid();
      final snap = await _firestore.experiments(uid).doc(id).get();
      if (!snap.exists) return null;
      return Experiment.fromMap(snap.id, snap.data()!);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<Experiment> start({
    required String batchId,
    required int sampleSize,
    required Medium medium,
    required double temperatureC,
    required DateTime startDate,
    String notes = '',
  }) async {
    try {
      final uid = _auth.requireUid();
      final batchRef = _firestore.batches(uid).doc(batchId);
      final snap = await batchRef.get();
      if (!snap.exists) throw const NotFoundFailure('Batch not found');
      final batch = Batch.fromMap(snap.id, snap.data()!);

      final error = ExperimentValidators.sampleSize(
        sampleSize.toString(),
        stock: batch.quantityOnHand,
      ) ??
          ExperimentValidators.temperature(temperatureC.toString()) ??
          ExperimentValidators.startDate(
            startDate,
            acquiredDate: batch.acquiredDate,
          ) ??
          ExperimentValidators.medium(medium.name);
      if (error != null) throw RuleFailure(error);

      final ref = _firestore.experiments(uid).doc();
      final now = DateTime.now();
      final experiment = Experiment(
        id: ref.id,
        batchId: batch.id,
        species: batch.species,
        variety: batch.variety,
        storageCondition: batch.storageCondition,
        acquiredType: batch.acquiredType,
        acquiredDate: batch.acquiredDate,
        sampleSize: sampleSize,
        medium: medium,
        temperatureC: temperatureC,
        startDate: startDate,
        notes: notes.trim(),
        createdAt: now,
        updatedAt: now,
      );

      final writes = _firestore.writeBatch();
      writes.set(ref, experiment.toMap());
      writes.update(batchRef, {
        'experimentCount': FieldValue.increment(1),
        if (batch.quantityOnHand != null)
          'quantityOnHand': FieldValue.increment(-sampleSize),
        'updatedAt': Timestamp.fromDate(now),
      });
      await _firestore.commit(writes);
      return experiment;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> complete(String id) {
    return _transition(id, ExperimentStatus.running, ExperimentStatus.completed);
  }

  Future<void> cancel(String id) {
    return _transition(id, ExperimentStatus.running, ExperimentStatus.cancelled);
  }

  Future<void> reopen(String id) {
    return _transition(id, ExperimentStatus.completed, ExperimentStatus.running);
  }

  Future<void> _transition(
      String id,
      ExperimentStatus from,
      ExperimentStatus to,
      ) async {
    try {
      final uid = _auth.requireUid();
      final ref = _firestore.experiments(uid).doc(id);
      final snap = await ref.get();
      if (!snap.exists) throw const NotFoundFailure('Experiment not found');

      final experiment = Experiment.fromMap(snap.id, snap.data()!);
      if (experiment.status != from) {
        throw RuleFailure(
          'This change is not allowed for a '
              '${experiment.status.label.toLowerCase()} experiment',
        );
      }

      await _firestore.write(ref.update({
        'status': to.name,
        'endDate': to == ExperimentStatus.running
            ? FieldValue.delete()
            : AppDateUtils.toKey(DateTime.now()),
        'updatedAt': Timestamp.now(),
      }));
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<({int observations, int photos})> describeDeletion(String id) async {
    try {
      final uid = _auth.requireUid();
      final snap = await _firestore.observations(uid, id).get();
      final observations =
      snap.docs.map((d) => Observation.fromMap(d.data())).toList();
      final photoCount =
      observations.fold<int>(0, (sum, o) => sum + o.photos.length);
      return (observations: observations.length, photos: photoCount);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      final uid = _auth.requireUid();
      final ref = _firestore.experiments(uid).doc(id);
      final snap = await ref.get();
      if (!snap.exists) throw const NotFoundFailure('Experiment not found');
      final experiment = Experiment.fromMap(snap.id, snap.data()!);

      final observationDocs = await _firestore.observations(uid, id).get();
      final photos = observationDocs.docs
          .expand((d) => Observation.fromMap(d.data()).photos)
          .toList();

      final writes = _firestore.writeBatch();
      for (final doc in observationDocs.docs) {
        writes.delete(doc.reference);
      }
      writes.delete(ref);
      writes.update(_firestore.batches(uid).doc(experiment.batchId), {
        'experimentCount': FieldValue.increment(-1),
        'updatedAt': Timestamp.now(),
      });
      await _firestore.commit(writes);

      await _photos.deleteFiles(photos);
      await _photos.removeExperimentFolder(id);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }
}

Never _rethrow(Object error, StackTrace stackTrace) {
  throw ErrorMapper.map(error);
}