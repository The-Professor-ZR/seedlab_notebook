import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreSource {
  FirestoreSource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const Duration _localWait = Duration(seconds: 2);

  static void configure() {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  DocumentReference<Map<String, dynamic>> userDoc(String uid) {
    return _db.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> batches(String uid) {
    return userDoc(uid).collection('batches');
  }

  CollectionReference<Map<String, dynamic>> experiments(String uid) {
    return userDoc(uid).collection('experiments');
  }

  CollectionReference<Map<String, dynamic>> observations(
      String uid,
      String experimentId,
      ) {
    return experiments(uid).doc(experimentId).collection('observations');
  }

  WriteBatch writeBatch() => _db.batch();

  Future<void> commit(WriteBatch batch) => _waitLocal(batch.commit());

  Future<void> write(Future<void> operation) => _waitLocal(operation);

  Future<void> _waitLocal(Future<void> operation) {
    return operation.timeout(_localWait, onTimeout: () {});
  }

  Future<void> deleteAllUserData(String uid) async {
    final experimentDocs = await experiments(uid).get();
    for (final doc in experimentDocs.docs) {
      final observationDocs =
      await doc.reference.collection('observations').get();
      await _deleteAll(observationDocs.docs.map((d) => d.reference));
    }
    await _deleteAll(experimentDocs.docs.map((d) => d.reference));

    final batchDocs = await batches(uid).get();
    await _deleteAll(batchDocs.docs.map((d) => d.reference));

    await userDoc(uid).delete();
  }

  Future<void> _deleteAll(
      Iterable<DocumentReference<Map<String, dynamic>>> refs,
      ) async {
    final list = refs.toList();
    for (var i = 0; i < list.length; i += 400) {
      final chunk = _db.batch();
      for (final ref in list.skip(i).take(400)) {
        chunk.delete(ref);
      }
      await chunk.commit();
    }
  }
}