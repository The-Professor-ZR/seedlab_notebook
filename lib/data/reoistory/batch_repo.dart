import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../core/constants/strings.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../core/validators/batch_validator.dart';
import '../model/app_user.dart';
import '../model/batch.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';

class BatchRepo {
  BatchRepo({AuthSource? auth, FirestoreSource? firestore})
      : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource();

  final AuthSource _auth;
  final FirestoreSource _firestore;

  Stream<List<Batch>> watchBatches() {
    final uid = _auth.requireUid();
    return _firestore
        .batches(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => Batch.fromMap(d.id, d.data())).toList())
        .handleError(_rethrow);
  }

  Stream<Batch?> watchBatch(String id) {
    final uid = _auth.requireUid();
    return _firestore
        .batches(uid)
        .doc(id)
        .snapshots()
        .map((s) => s.exists ? Batch.fromMap(s.id, s.data()!) : null)
        .handleError(_rethrow);
  }

  Future<Batch?> getBatch(String id) async {
    try {
      final uid = _auth.requireUid();
      final snap = await _firestore.batches(uid).doc(id).get();
      if (!snap.exists) return null;
      return Batch.fromMap(snap.id, snap.data()!);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<Batch> add(Batch draft) async {
    try {
      final uid = _auth.requireUid();
      _validate(draft);

      final ref = _firestore.batches(uid).doc();
      final now = DateTime.now();
      final batch = draft.copyWith(
        id: ref.id,
        experimentCount: 0,
        archived: false,
        createdAt: now,
        updatedAt: now,
      );
      await _firestore.write(ref.set(batch.toMap()));
      return batch;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<Batch> update(Batch batch) async {
    try {
      final uid = _auth.requireUid();
      _validate(batch);

      final updated = batch.copyWith(updatedAt: DateTime.now());
      await _firestore.write(
        _firestore.batches(uid).doc(batch.id).update(updated.toUpdateMap()),
      );
      return updated;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> setArchived(String id, bool archived) async {
    try {
      final uid = _auth.requireUid();
      await _firestore.write(
        _firestore.batches(uid).doc(id).update({
          'archived': archived,
          'updatedAt': Timestamp.now(),
        }),
      );
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      final uid = _auth.requireUid();
      final ref = _firestore.batches(uid).doc(id);
      final snap = await ref.get();
      if (!snap.exists) throw const NotFoundFailure();

      final batch = Batch.fromMap(snap.id, snap.data()!);
      if (batch.experimentCount > 0) {
        throw RuleFailure(AppStrings.deleteBatchBlocked);
      }

      final linked = await _firestore
          .experiments(uid)
          .where('batchId', isEqualTo: id)
          .limit(1)
          .get();
      if (linked.docs.isNotEmpty) {
        throw RuleFailure(AppStrings.deleteBatchBlocked);
      }

      await _firestore.write(ref.delete());
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  void _validate(Batch b) {
    final error = BatchValidators.species(b.species) ??
        BatchValidators.acquiredDate(b.acquiredDate) ??
        BatchValidators.storageCondition(b.storageCondition.name) ??
        BatchValidators.quantity(b.quantityOnHand?.toString()) ??
        BatchValidators.optionalText(b.variety) ??
        BatchValidators.optionalText(b.source);
    if (error != null) throw ValidationFailure(error);
  }
}

Never _rethrow(Object error, StackTrace stackTrace) {
  throw ErrorMapper.map(error);
}