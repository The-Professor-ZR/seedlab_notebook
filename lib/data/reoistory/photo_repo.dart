import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart' show ImageSource;

import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../model/observation.dart';
import '../model/observation_photo.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../core/errors/error_mapper.dart';
import '../model/app_user.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/photo_backup_source.dart';
import '../source/prefs_source.dart';

class _PhotoRef {
  const _PhotoRef({
    required this.experimentId,
    required this.observationId,
    required this.photo,
  });

  final String experimentId;
  final String observationId;
  final ObservationPhoto photo;
}

class PhotoRepo {
  PhotoRepo({
    AuthSource? auth,
    FirestoreSource? firestore,
    PhotoStore? store,
    PhotoBackupSource? backup,
  })  : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource(),
        _store = store ?? PhotoStore(),
        _backup = backup ?? PhotoBackupSource();

  final AuthSource _auth;
  final FirestoreSource _firestore;
  final PhotoStore _store;
  final PhotoBackupSource _backup;

  Future<ObservationPhoto?> addPhoto({
    required ImageSource source,
    required String experimentId,
  }) async {
    try {
      final saved = await _store.pickAndSave(
        source: source,
        experimentId: experimentId,
      );
      if (saved == null) return null;
      return ObservationPhoto(id: saved.id, localPath: saved.path);
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied' ||
          e.code == 'photo_access_denied') {
        throw const DevicePermissionFailure();
      }
      throw const StorageFailure();
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> attachPhoto({
    required String experimentId,
    required String observationId,
    required ObservationPhoto photo,
  }) async {
    try {
      final uid = _auth.requireUid();
      await _ensureRunning(uid, experimentId);
      final ref = _firestore.observations(uid, experimentId).doc(observationId);
      final snap = await ref.get();
      if (!snap.exists) throw const NotFoundFailure();

      final observation = Observation.fromMap(snap.data()!);
      final photos = [...observation.photos, photo];
      await _firestore.write(ref.update({
        'photos': photos.map((p) => p.toMap()).toList(),
        'updatedAt': Timestamp.now(),
      }));
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> discardUnsaved(ObservationPhoto photo) => deleteFiles([photo]);

  Future<bool> fileExists(String path) => _store.exists(path);

  Future<void> deletePhoto({
    required String experimentId,
    required String observationId,
    required String photoId,
  }) async {
    try {
      final uid = _auth.requireUid();
      await _ensureRunning(uid, experimentId);
      final ref = _firestore.observations(uid, experimentId).doc(observationId);
      final snap = await ref.get();
      if (!snap.exists) throw const NotFoundFailure();

      final observation = Observation.fromMap(snap.data()!);
      final target =
          observation.photos.where((p) => p.id == photoId).firstOrNull;
      if (target == null) throw const NotFoundFailure();

      final remaining =
      observation.photos.where((p) => p.id != photoId).toList();
      await _firestore.write(ref.update({
        'photos': remaining.map((p) => p.toMap()).toList(),
        'updatedAt': Timestamp.now(),
      }));
      await deleteFiles([target]);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> deleteFiles(List<ObservationPhoto> photos) async {
    for (final photo in photos) {
      try {
        await _store.delete(photo.localPath);
      } catch (_) {}
      final url = photo.remoteUrl;
      if (url != null) {
        try {
          await _backup.delete(url).timeout(const Duration(seconds: 5));
        } catch (_) {}
      }
    }
  }

  Future<void> removeExperimentFolder(String experimentId) async {
    try {
      await _store.deleteExperimentFolder(experimentId);
    } catch (_) {}
  }

  Future<List<ObservationPhoto>> photosForExperiment(
      String experimentId,
      ) async {
    try {
      final uid = _auth.requireUid();
      final snap =
      await _firestore.observations(uid, experimentId).orderBy('date').get();
      return snap.docs
          .expand((d) => Observation.fromMap(d.data()).photos)
          .toList();
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<PhotoCounts> loadCounts() async {
    try {
      final refs = await _allPhotoRefs(_auth.requireUid());
      final backedUp = refs
          .where((r) => r.photo.status == PhotoBackupStatus.backedUp)
          .length;
      return PhotoCounts(
        onPhone: refs.length,
        backedUp: backedUp,
        waiting: refs.length - backedUp,
      );
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<({int uploaded, int failed})> backUpPending({
    required void Function(int processed, int total) onProgress,
  }) async {
    try {
      final uid = _auth.requireUid();
      final pending = (await _allPhotoRefs(uid))
          .where((r) => r.photo.status != PhotoBackupStatus.backedUp)
          .toList();

      var uploaded = 0;
      var failed = 0;
      onProgress(0, pending.length);

      for (final item in pending) {
        final ok = await _uploadOne(uid, item);
        if (ok) {
          uploaded++;
        } else {
          failed++;
        }
        onProgress(uploaded + failed, pending.length);
      }
      return (uploaded: uploaded, failed: failed);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<bool> retryPhoto({
    required String experimentId,
    required String observationId,
    required String photoId,
  }) async {
    try {
      final uid = _auth.requireUid();
      final snap = await _firestore
          .observations(uid, experimentId)
          .doc(observationId)
          .get();
      if (!snap.exists) throw const NotFoundFailure();

      final photo = Observation.fromMap(snap.data()!)
          .photos
          .where((p) => p.id == photoId)
          .firstOrNull;
      if (photo == null) throw const NotFoundFailure();

      return await _uploadOne(
        uid,
        _PhotoRef(
          experimentId: experimentId,
          observationId: observationId,
          photo: photo,
        ),
      );
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<bool> _uploadOne(String uid, _PhotoRef item) async {
    final previous = item.photo.status;
    await _setStatus(uid, item, PhotoBackupStatus.uploading);

    final file = File(item.photo.localPath);
    if (!await file.exists()) {
      await _setStatus(uid, item, PhotoBackupStatus.uploadFailed);
      return false;
    }

    try {
      final url = await _backup.upload(
        uid: uid,
        experimentId: item.experimentId,
        photoId: item.photo.id,
        file: file,
      );
      await _setStatus(uid, item, PhotoBackupStatus.backedUp, remoteUrl: url);
      return true;
    } catch (e) {
      final failure = ErrorMapper.map(e);
      if (failure is NetworkFailure) {
        await _setStatus(uid, item, previous);
        throw failure;
      }
      await _setStatus(uid, item, PhotoBackupStatus.uploadFailed);
      return false;
    }
  }

  Future<void> _setStatus(
      String uid,
      _PhotoRef item,
      PhotoBackupStatus status, {
        String? remoteUrl,
      }) async {
    final ref =
    _firestore.observations(uid, item.experimentId).doc(item.observationId);
    final snap = await ref.get();
    if (!snap.exists) return;

    final observation = Observation.fromMap(snap.data()!);
    final photos = observation.photos
        .map((p) => p.id == item.photo.id
        ? p.copyWith(status: status, remoteUrl: remoteUrl)
        : p)
        .toList();
    await _firestore.write(ref.update({
      'photos': photos.map((p) => p.toMap()).toList(),
    }));
  }

  Future<List<_PhotoRef>> _allPhotoRefs(String uid) async {
    final result = <_PhotoRef>[];
    final experiments = await _firestore.experiments(uid).get();
    for (final experiment in experiments.docs) {
      final observations =
      await experiment.reference.collection('observations').get();
      for (final doc in observations.docs) {
        final observation = Observation.fromMap(doc.data());
        for (final photo in observation.photos) {
          result.add(_PhotoRef(
            experimentId: experiment.id,
            observationId: doc.id,
            photo: photo,
          ));
        }
      }
    }
    return result;
  }

  Future<void> _ensureRunning(String uid, String experimentId) async {
    final snap = await _firestore.experiments(uid).doc(experimentId).get();
    final status = ExperimentStatus.fromName(snap.data()?['status'] as String?);
    if (snap.exists && status != ExperimentStatus.running) {
      throw const RuleFailure('Reopen the experiment to change photos');
    }
  }
}