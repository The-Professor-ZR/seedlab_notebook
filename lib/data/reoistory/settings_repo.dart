import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../core/constants/app_constants.dart';
import '../../core/constants/enums.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../core/validators/auth_validators.dart';
import '../model/app_user.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';

class SettingsRepo {
  SettingsRepo({
    AuthSource? auth,
    FirestoreSource? firestore,
    PrefsSource? prefs,
  })  : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource(),
        _prefs = prefs ?? PrefsSource();

  final AuthSource _auth;
  final FirestoreSource _firestore;
  final PrefsSource _prefs;

  String get appVersion => AppConstants.appVersion;

  Future<bool> isOnboardingSeen() => _prefs.onboardingSeen();

  Future<void> markOnboardingSeen() => _prefs.setOnboardingSeen(true);

  Future<TempUnit> getTempUnit() => _prefs.tempUnit();

  Future<void> setTempUnit(TempUnit unit) async {
    await _prefs.setTempUnit(unit);
    await _mergeIntoProfile({'tempUnit': unit.name});
  }

  Future<bool> isPhotoBackupEnabled() => _prefs.photoBackupEnabled();

  Future<void> setPhotoBackupEnabled(bool enabled) async {
    await _prefs.setPhotoBackupEnabled(enabled);
    await _mergeIntoProfile({'photoBackupEnabled': enabled});
  }

  Stream<AppUser?> watchProfile() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore.userDoc(user.uid).snapshots().map((snap) {
      final data = snap.data();
      if (data == null) {
        return AppUser(
          uid: user.uid,
          displayName: user.displayName ?? '',
          email: user.email ?? '',
          createdAt: DateTime.now(),
        );
      }
      final profile = AppUser.fromMap(user.uid, data);
      return profile.email.isEmpty
          ? AppUser(
        uid: profile.uid,
        displayName: profile.displayName,
        email: user.email ?? '',
        tempUnit: profile.tempUnit,
        photoBackupEnabled: profile.photoBackupEnabled,
        createdAt: profile.createdAt,
      )
          : profile;
    }).handleError(_rethrow);
  }

  Future<void> updateName(String name) async {
    try {
      final error = AuthValidators.name(name);
      if (error != null) throw ValidationFailure(error);

      final uid = _auth.requireUid();
      await _firestore.write(
        _firestore.userDoc(uid).set(
          {'displayName': name.trim()},
          SetOptions(merge: true),
        ),
      );
      try {
        await _auth.updateDisplayName(name.trim());
      } catch (_) {}
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> _mergeIntoProfile(Map<String, dynamic> data) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _firestore.write(
        _firestore.userDoc(uid).set(data, SetOptions(merge: true)),
      );
    } catch (_) {}
  }
}

Never _rethrow(Object error, StackTrace stackTrace) {
  throw ErrorMapper.map(error);
}