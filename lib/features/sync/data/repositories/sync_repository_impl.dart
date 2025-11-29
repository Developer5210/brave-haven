// sync_repository_impl.dart
import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../interest_profiles/data/models/interest_profile_model.dart';
import '../../../journals/data/models/jnl_model.dart';
import '../../../notes/data/models/notes_model.dart';
import '../../../trusted_contacts/data/models/trusted_contact_model.dart';
import '../../../wake_words/data/models/evidence_model.dart';
import '../../../wake_words/data/models/sos_model.dart';
import '../../../wake_words/data/models/wake_word_model.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/file_upload_datasource.dart';
import '../datasources/sync_local_datasource.dart';
import '../datasources/sync_remote_datasource.dart';

class SyncRepositoryImpl implements SyncRepository {
  final _localSource = sl<SyncLocalDatasource>();
  final _remoteSource = sl<SyncRemoteDatasource>();
  final _fileSource = sl<FileUploadDatasource>();

  @override
  Future<MyError?> replaceUserIdPlaceholders(String actualUserId) {
    return _localSource.replaceUserIdPlaceholders(actualUserId);
  }

  @override
  Stream<SyncProgress> syncAllData() async* {
    try {
      // 1. Sync Interest Profiles
      yield* _syncInterestProfiles();

      // 2. Sync Journals (AI Messages)
      yield* _syncJournals();

      // 3. Sync Notes
      yield* _syncNotes();

      // 4. Sync Trusted Contacts
      yield* _syncTrustedContacts();

      // 5. Sync Wake Words
      yield* _syncWakeWords();

      // 6. Sync Evidence
      yield* _syncEvidence();

      // 7. Sync SOS History
      yield* _syncSosHistory();

      // Complete
      yield SyncProgress(
        currentCollection: 'Completed',
        totalRecords: 0,
        syncedRecords: 0,
        percentage: 100,
        status: SyncStatus.completed,
      );
    } catch (e) {
      yield SyncProgress(
        currentCollection: 'Error',
        totalRecords: 0,
        syncedRecords: 0,
        percentage: 0,
        status: SyncStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ---------- Helpers ----------
  String _inferExt(String? localPath, {String fallback = 'm4a'}) {
    if (localPath == null || localPath.isEmpty) return fallback;
    final ext = p.extension(localPath).replaceFirst('.', '').toLowerCase();
    if (ext.isEmpty) return fallback;
    const allowed = {'m4a', 'aac', 'mp3', 'wav'};
    return allowed.contains(ext) ? ext : fallback;
  }

  // ========== Interest Profiles ==========
  Stream<SyncProgress> _syncInterestProfiles() async* {
    yield SyncProgress(
      currentCollection: 'Interest Profiles',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingInterestProfiles,
    );

    final result = await _localSource.getUnsyncedRecords('interest_profiles');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'Interest Profiles',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<InterestProfileModel>(
        collectionName: 'interest_profiles',
        tableName: 'interest_profiles',
        idColumn: 'profile_id',
        records: records,
        fromJson: InterestProfileModel.fromJson,
        toFirestore: (model) async {
          // Upload image if base64
          String? imageUrl = model.imageUrl;
          if (imageUrl != null &&
              imageUrl.isNotEmpty &&
              imageUrl != 'no-image-url' &&
              imageUrl.startsWith('data:image')) {
            final uploadResult = await _uploadBase64Image(
              base64Data: imageUrl,
              storagePath:
                  'users/${model.userId}/profiles/${model.profileId}.jpg',
            );
            uploadResult.fold((e) => null, (url) => imageUrl = url);
          }

          return {
            'user_id': model.userId,
            'name': model.name,
            'email': model.email,
            'phone': model.phone,
            'gender': model.gender,
            'address': model.address,
            'image_url': imageUrl,
            'social_links': jsonEncode(
              (model.socialLinks ?? []).map((e) => e.toJson()).toList(),
            ),
            'last_modified_at': model.lastModifiedAt?.toIso8601String(),
          };
        },
        status: SyncStatus.syncingInterestProfiles,
      ),
    )) {
      yield progress;
    }
  }

  // ========== Journals (AI Messages) ==========
  Stream<SyncProgress> _syncJournals() async* {
    yield SyncProgress(
      currentCollection: 'ai_messages',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingJournals,
    );

    final result = await _localSource.getUnsyncedRecords('ai_messages');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'ai_messages',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<MyAiMessageModel>(
        collectionName: 'ai_messages',
        tableName: 'ai_messages',
        idColumn: 'message_id',
        records: records,
        fromJson: MyAiMessageModel.fromDbRow,
        toFirestore: (model) async {
          // Sanitize request (never upload local voice path)
          final req = model.request;
          final Map<String, dynamic> requestMap = Map<String, dynamic>.from(
            req?.toJson() ?? {},
          );
          // strip any local-path keys
          requestMap.remove('voice_path');
          requestMap.remove('voicePath');

          // Prepare voice_url
          String? voiceUrl =
              (requestMap['voice_url'] ?? requestMap['voiceUrl']) as String?;
          final String? voicePath = req?.voicePath;

          // Upload voice file if we only have a local path
          if ((voiceUrl == null || voiceUrl.isEmpty) &&
              voicePath != null &&
              voicePath.isNotEmpty) {
            final ext = _inferExt(voicePath);
            final uploaded = await _fileSource.uploadFile(
              localPath: voicePath,
              storagePath:
                  'users/${model.userId}/ai_messages/${model.messageId}.$ext',
            );
            uploaded.fold(
              (e) => null,
              // do nothing on failure; do not write local path
              (url) => voiceUrl = url,
            );
          }

          if (voiceUrl != null && (voiceUrl?.isNotEmpty ?? false)) {
            requestMap['voice_url'] = voiceUrl;
          } else {
            requestMap.remove('voice_url');
            requestMap.remove('voiceUrl');
          }

          return {
            'user_id': model.userId,
            'interest_profile_id': model.interestProfileId,
            'request': requestMap, // sanitized, URL-only
            'response': model.response?.toJson(),
            'wave_forms': model.waveForms,
            'last_modified_at': model.lastModifiedAt?.toIso8601String(),
          };
        },
        status: SyncStatus.syncingJournals,
      ),
    )) {
      yield progress;
    }
  }

  // ========== Notes ==========
  Stream<SyncProgress> _syncNotes() async* {
    yield SyncProgress(
      currentCollection: 'Notes',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingNotes,
    );

    final result = await _localSource.getUnsyncedRecords('notes');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'Notes',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<NotesModel>(
        collectionName: 'notes',
        tableName: 'notes',
        idColumn: 'notes_id',
        records: records,
        fromJson: NotesModel.fromJson,
        toFirestore: (model) async => {
          'user_id': model.userId,
          'title': model.title,
          'detail': model.detail,
          'is_secret': model.isSecret,
          'last_modified_at': model.lastModifiedAt?.toIso8601String(),
        },
        status: SyncStatus.syncingNotes,
      ),
    )) {
      yield progress;
    }
  }

  // ========== Trusted Contacts ==========
  Stream<SyncProgress> _syncTrustedContacts() async* {
    yield SyncProgress(
      currentCollection: 'Trusted Contacts',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingTrustedContacts,
    );

    final result = await _localSource.getUnsyncedRecords('trusted_contacts');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'Trusted Contacts',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<TrustedContactModel>(
        collectionName: 'trusted_contacts',
        tableName: 'trusted_contacts',
        idColumn: 'contact_id',
        records: records,
        fromJson: TrustedContactModel.fromJson,
        toFirestore: (model) async => {
          'user_id': model.userId,
          'name': model.name,
          'phone': model.phone,
          'contact_type': model.contactType,
          'share_live_location': model.shareLiveLocation,
          'share_interest_profile': model.shareInterestProfile,
          'last_modified_at': model.lastModifiedAt?.toIso8601String(),
        },
        status: SyncStatus.syncingTrustedContacts,
      ),
    )) {
      yield progress;
    }
  }

  // ========== Wake Words ==========
  Stream<SyncProgress> _syncWakeWords() async* {
    yield SyncProgress(
      currentCollection: 'Wake Words',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingWakeWords,
    );

    final result = await _localSource.getUnsyncedRecords('wake_words');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'Wake Words',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<WakeWordModel>(
        collectionName: 'wake_words',
        tableName: 'wake_words',
        idColumn: 'wake_word_id',
        records: records,
        fromJson: WakeWordModel.fromJson,
        toFirestore: (model) async {
          String? audioUrl;
          final localPath = model.audioPath;
          if (localPath != null && localPath.isNotEmpty) {
            final ext = _inferExt(localPath, fallback: 'mp3');
            final upload = await _fileSource.uploadFile(
              localPath: localPath,
              storagePath:
                  'users/${model.userId}/wake_words/${model.wakeWordId}.$ext',
            );
            upload.fold(
              (e) => null, // do not store local path
              (url) => audioUrl = url,
            );
          }

          final data = <String, dynamic>{
            'user_id': model.userId,
            'text': model.text,
            'category': model.category,
            'last_modified_at': model.lastModifiedAt.toIso8601String(),
          };
          if (audioUrl != null && (audioUrl?.isNotEmpty ?? false)) {
            data['audio_url'] = audioUrl;
          }
          return data;
        },
        status: SyncStatus.syncingWakeWords,
      ),
    )) {
      yield progress;
    }
  }

  // ========== Evidence ==========
  Stream<SyncProgress> _syncEvidence() async* {
    yield SyncProgress(
      currentCollection: 'Evidence',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingEvidence,
    );

    final result = await _localSource.getUnsyncedRecords('evidence');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'Evidence',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<EvidenceModel>(
        collectionName: 'evidence',
        tableName: 'evidence',
        idColumn: 'evidence_id',
        records: records,
        fromJson: EvidenceModel.fromJson,
        toFirestore: (model) async {
          String? recordingUrl;
          final localPath = model.recordingPath;
          if (localPath?.isNotEmpty ?? false) {
            final ext = _inferExt(localPath, fallback: 'mp3');
            final upload = await _fileSource.uploadFile(
              localPath: localPath,
              storagePath:
                  'users/${model.userId}/evidence/${model.evidenceId}.$ext',
            );
            upload.fold(
              (e) => null, // do not store local path
              (url) => recordingUrl = url,
            );
          }

          final data = <String, dynamic>{
            'user_id': model.userId,
            'profile_id': model.profileId,
            'wake_word': model.wakeWord,
            'wave_forms': model.waveForms,
            'last_modified_at': model.lastModifiedAt.toIso8601String(),
          };
          if (recordingUrl != null && (recordingUrl?.isNotEmpty ?? false)) {
            data['recording_url'] = recordingUrl;
          }
          return data;
        },
        status: SyncStatus.syncingEvidence,
      ),
    )) {
      yield progress;
    }
  }

  // ========== SOS History ==========
  Stream<SyncProgress> _syncSosHistory() async* {
    yield SyncProgress(
      currentCollection: 'SOS History',
      totalRecords: 0,
      syncedRecords: 0,
      percentage: 0,
      status: SyncStatus.syncingSosHistory,
    );

    final result = await _localSource.getUnsyncedRecords('sos_history');

    await for (final progress in result.fold(
      (error) async* {
        yield SyncProgress(
          currentCollection: 'SOS History',
          totalRecords: 0,
          syncedRecords: 0,
          percentage: 0,
          status: SyncStatus.error,
          errorMessage: error.message,
        );
      },
      (records) => _syncCollection<SosModel>(
        collectionName: 'sos_history',
        tableName: 'sos_history',
        idColumn: 'sos_id',
        records: records,
        fromJson: SosModel.fromJson,
        toFirestore: (model) async => model.toFirestore(),
        status: SyncStatus.syncingSosHistory,
      ),
    )) {
      yield progress;
    }
  }

  // ========== Generic Sync Collection ==========
  Stream<SyncProgress> _syncCollection<T>({
    required String collectionName,
    required String tableName,
    required String idColumn,
    required List<Map<String, dynamic>> records,
    required T Function(Map<String, dynamic>) fromJson,
    required Future<Map<String, dynamic>> Function(T) toFirestore,
    required SyncStatus status,
  }) async* {
    final total = records.length;

    if (total == 0) {
      yield SyncProgress(
        currentCollection: collectionName,
        totalRecords: 0,
        syncedRecords: 0,
        percentage: 100,
        status: status,
      );
      return;
    }

    int synced = 0;

    for (final record in records) {
      try {
        final model = fromJson(record);
        final recordId = record[idColumn] as String;

        // Prepare Firestore data
        final firestoreData = await toFirestore(model);

        // Sync to Firestore
        final error = await _remoteSource.syncDocument(
          collection: collectionName,
          documentId: recordId,
          data: firestoreData,
        );

        if (error != null) {
          // Update sync error in local DB
          await _localSource.updateSyncError(
            tableName: tableName,
            idColumn: idColumn,
            recordId: recordId,
            error: error.message,
          );

          // Yield error progress
          yield SyncProgress(
            currentCollection: collectionName,
            totalRecords: total,
            syncedRecords: synced,
            percentage: (synced / total) * 100,
            status: SyncStatus.error,
            errorMessage: error.message,
            failedRecordId: recordId,
          );

          // Stop sync on error
          return;
        }

        // Mark as synced
        await _localSource.markAsSynced(
          tableName: tableName,
          idColumn: idColumn,
          recordId: recordId,
        );

        synced++;

        // Yield progress
        yield SyncProgress(
          currentCollection: collectionName,
          totalRecords: total,
          syncedRecords: synced,
          percentage: (synced / total) * 100,
          status: status,
        );
      } catch (e) {
        final recordId = record[idColumn] as String;

        // Update sync error
        await _localSource.updateSyncError(
          tableName: tableName,
          idColumn: idColumn,
          recordId: recordId,
          error: e.toString(),
        );

        // Yield error
        yield SyncProgress(
          currentCollection: collectionName,
          totalRecords: total,
          syncedRecords: synced,
          percentage: (synced / total) * 100,
          status: SyncStatus.error,
          errorMessage: e.toString(),
          failedRecordId: recordId,
        );

        return;
      }
    }
  }

  // ========== Helper: Upload Base64 Image ==========
  Future<Either<MyError, String>> _uploadBase64Image({
    required String base64Data,
    required String storagePath,
  }) async {
    // Placeholder – decode and upload if you actually use base64 images.
    return Right(base64Data);
  }

  @override
  Future<Either<MyError, String>> uploadFile({
    required String localPath,
    required String storagePath,
  }) {
    return _fileSource.uploadFile(
      localPath: localPath,
      storagePath: storagePath,
    );
  }

  @override
  Future<MyError?> markAsSynced({
    required String tableName,
    required String idColumn,
    required String recordId,
  }) {
    return _localSource.markAsSynced(
      tableName: tableName,
      idColumn: idColumn,
      recordId: recordId,
    );
  }

  @override
  Future<MyError?> updateSyncError({
    required String tableName,
    required String idColumn,
    required String recordId,
    required String error,
  }) {
    return _localSource.updateSyncError(
      tableName: tableName,
      idColumn: idColumn,
      recordId: recordId,
      error: error,
    );
  }

  @override
  Future<MyError?> forceDeleteRecord({
    required String tableName,
    required String idColumn,
    required String recordId,
  }) {
    return _localSource.forceDeleteRecord(
      tableName: tableName,
      idColumn: idColumn,
      recordId: recordId,
    );
  }

  @override
  Future<Either<MyError, Map<String, int>>> getAllUnsyncedCounts() async {
    try {
      final tables = [
        'interest_profiles',
        'ai_messages',
        'notes',
        'trusted_contacts',
        'wake_words',
        'evidence',
        'sos_history',
      ];

      final counts = <String, int>{};

      for (final table in tables) {
        final result = await _localSource.getUnsyncedCount(table);
        result.fold(
          (error) => counts[table] = -1, // -1 indicates error
          (count) => counts[table] = count,
        );
      }

      return Right(counts);
    } catch (e) {
      return Left(MyError('Failed to get sync counts: $e'));
    }
  }

  @override
  Future<bool> checkUserHasFirestoreData(String userId) {
    return _remoteSource.userHasFirestoreData(userId);
  }

  @override
  Future<MyError?> clearAllLocalData() {
    return _localSource.clearAllLocalData();
  }

  @override
  Future<Either<MyError, Map<String, List<String>>>>
  getUnsyncedRecordDetails() {
    return _localSource.getUnsyncedRecordDetails();
  }

  @override
  Stream<DownloadProgress> downloadAllFirebaseData(String userId) async* {
    try {
      yield DownloadProgress(
        currentCollection: 'Checking for data...',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.checking,
      );

      // 1. Download Interest Profiles
      yield* _downloadInterestProfiles(userId);

      // 2. Download Journals (AI Messages)
      yield* _downloadJournals(userId);

      // 3. Download Notes
      yield* _downloadNotes(userId);

      // 4. Download Trusted Contacts
      yield* _downloadTrustedContacts(userId);

      // 5. Download Wake Words
      yield* _downloadWakeWords(userId);

      // 6. Download Evidence
      yield* _downloadEvidence(userId);

      // 7. Download SOS History
      yield* _downloadSosHistory(userId);

      // Complete
      yield DownloadProgress(
        currentCollection: 'Download Complete',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 100,
        status: DownloadStatus.completed,
      );
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'Error',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download Interest Profiles ==========
  Stream<DownloadProgress> _downloadInterestProfiles(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'Interest Profiles',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingInterestProfiles,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'interest_profiles',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = InterestProfileModel.fromJson(doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'interest_profiles',
          model
              .copyWith(profileId: doc['id'] as String, isSynced: true)
              .toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'Interest Profiles',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingInterestProfiles,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'Interest Profiles',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download Journals (AI Messages) ==========
  Stream<DownloadProgress> _downloadJournals(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'AI Messages',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingJournals,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'ai_messages',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = MyAiMessageModel.fromJson(doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'ai_messages',
          model
              .copyWith(messageId: doc['id'] as String, isSynced: true)
              .toDbRow(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'AI Messages',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingJournals,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'AI Messages',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download Notes ==========
  Stream<DownloadProgress> _downloadNotes(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'Notes',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingNotes,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'notes',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = NotesModel.fromJson(doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'notes',
          model.copyWith(notesId: doc['id'] as String, isSynced: true).toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'Notes',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingNotes,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'Notes',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download Trusted Contacts ==========
  Stream<DownloadProgress> _downloadTrustedContacts(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'Trusted Contacts',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingTrustedContacts,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'trusted_contacts',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = TrustedContactModel.fromJson(doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'trusted_contacts',
          model
              .copyWith(contactId: doc['id'] as String, isSynced: true)
              .toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'Trusted Contacts',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingTrustedContacts,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'Trusted Contacts',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download Wake Words ==========
  Stream<DownloadProgress> _downloadWakeWords(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'Wake Words',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingWakeWords,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'wake_words',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = WakeWordModel.fromJson(doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'wake_words',
          model
              .copyWith(wakeWordId: doc['id'] as String, isSynced: true)
              .toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'Wake Words',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingWakeWords,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'Wake Words',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download Evidence ==========
  Stream<DownloadProgress> _downloadEvidence(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'Evidence',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingEvidence,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'evidence',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = EvidenceModel.fromFirestore(doc['id'] as String, doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'evidence',
          model
              .copyWith(evidenceId: doc['id'] as String, isSynced: true)
              .toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'Evidence',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingEvidence,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'Evidence',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // ========== Download SOS History ==========
  Stream<DownloadProgress> _downloadSosHistory(String userId) async* {
    yield DownloadProgress(
      currentCollection: 'SOS History',
      totalRecords: 0,
      downloadedRecords: 0,
      percentage: 0,
      status: DownloadStatus.downloadingSosHistory,
    );

    try {
      final docs = await _remoteSource.downloadCollection(
        collection: 'sos_history',
        userId: userId,
      );

      final total = docs.length;
      int downloaded = 0;

      for (final doc in docs) {
        final model = SosModel.fromFirestore(doc['id'] as String, doc);

        final db = await DatabaseHelper.instance.database;
        await db.insert(
          'sos_history',
          model.copyWith(sosId: doc['id'] as String, isSynced: true).toJson(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        downloaded++;
        yield DownloadProgress(
          currentCollection: 'SOS History',
          totalRecords: total,
          downloadedRecords: downloaded,
          percentage: total > 0 ? (downloaded / total) * 100 : 100,
          status: DownloadStatus.downloadingSosHistory,
        );
      }
    } catch (e) {
      yield DownloadProgress(
        currentCollection: 'SOS History',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }
}
