// sync_remote_datasource.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/error.dart';

abstract class SyncRemoteDatasource {
  Future<MyError?> syncDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  });

  Future<bool> documentExists({
    required String collection,
    required String documentId,
  });

  Future<bool> userHasFirestoreData(String userId);

  Future<List<Map<String, dynamic>>> downloadCollection({
    required String collection,
    required String userId,
  });
}

class SyncRemoteDatasourceImpl implements SyncRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<MyError?> syncDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      final doc = _firestore.collection(collection).doc(documentId);
      final exists = (await doc.get()).exists;
      if (exists) {
        await doc.update(data);
      } else {
        await doc.set(data);
      }
      return null;
    } on FirebaseException catch (e) {
      return MyError(_mapFirestoreError(e));
    } catch (e) {
      return MyError('Sync failed: $e');
    }
  }

  @override
  Future<bool> documentExists({
    required String collection,
    required String documentId,
  }) async {
    try {
      final doc = await _firestore.collection(collection).doc(documentId).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> userHasFirestoreData(String userId) async {
    try {
      final collections = [
        'interest_profiles',
        'ai_messages',
        'notes',
        'trusted_contacts',
        'wake_words',
        'evidence',
        'sos_history',
      ];
      for (final c in collections) {
        final snap = await _firestore
            .collection(c)
            .where('user_id', isEqualTo: userId)
            .limit(1)
            .get();
        if (snap.docs.isNotEmpty) return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> downloadCollection({
    required String collection,
    required String userId,
  }) async {
    try {
      final snap = await _firestore
          .collection(collection)
          .where('user_id', isEqualTo: userId)
          .get();

      return snap.docs.map((d) {
        final data = d.data();
        data['id'] = d.id;
        return data;
      }).toList();
    } on FirebaseException catch (e) {
      throw Exception(_mapFirestoreError(e));
    } catch (e) {
      throw Exception('Download failed: $e');
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied';
      case 'unavailable':
        return 'Service unavailable. Check your connection';
      case 'not-found':
        return 'Document not found';
      case 'already-exists':
        return 'Document already exists';
      case 'deadline-exceeded':
        return 'Request timeout';
      default:
        return e.message ?? 'Firestore error';
    }
  }
}
