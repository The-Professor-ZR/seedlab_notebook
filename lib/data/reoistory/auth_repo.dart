import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../core/errors/error_mapper.dart';
import '../model/app_user.dart';
import '../source/auth_service.dart';
import '../source/firestore_source.dart';
import '../source/photo_store.dart';
import '../source/prefs_source.dart';

class AuthRepo {
  AuthRepo({
    AuthSource? auth,
    FirestoreSource? firestore,
    PhotoStore? photoStore,
    PrefsSource? prefs,
  })  : _auth = auth ?? AuthSource(),
        _firestore = firestore ?? FirestoreSource(),
        _photoStore = photoStore ?? PhotoStore(),
        _prefs = prefs ?? PrefsSource();

  final AuthSource _auth;
  final FirestoreSource _firestore;
  final PhotoStore _photoStore;
  final PrefsSource _prefs;

  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _fromFirebase(user);
  }

  Stream<AppUser?> userChanges() {
    return _auth
        .userChanges()
        .map((user) => user == null ? null : _fromFirebase(user))
        .handleError(_rethrow);
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signIn(email.trim(), password);
      return _fromFirebase(credential.user!);
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signUp(email.trim(), password);
      final user = credential.user!;
      try {
        await _auth.updateDisplayName(name.trim());
      } catch (_) {}

      final profile = AppUser(
        uid: user.uid,
        displayName: name.trim(),
        email: email.trim(),
        createdAt: DateTime.now(),
      );
      await _firestore.write(_firestore.userDoc(user.uid).set(profile.toMap()));
      return profile;
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordReset(email.trim());
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  Future<void> deleteAccount({required String password}) async {
    try {
      final uid = _auth.requireUid();
      await _auth.reauthenticate(password);
      await _firestore.deleteAllUserData(uid);
      await _photoStore.deleteAll();
      await _prefs.clearUserSettings();
      await _auth.deleteCurrentUser();
    } catch (e) {
      throw ErrorMapper.map(e);
    }
  }

  AppUser _fromFirebase(User user) {
    return AppUser(
      uid: user.uid,
      displayName: user.displayName ?? '',
      email: user.email ?? '',
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }
}

Never _rethrow(Object error, StackTrace stackTrace) {
  throw ErrorMapper.map(error);
}