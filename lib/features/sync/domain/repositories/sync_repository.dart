import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';

abstract class SyncRepository {
  // Pre-sync: Replace user ID placeholders
  Future<MyError?> replaceUserIdPlaceholders(String actualUserId);

  // Sync all data
  Stream<SyncProgress> syncAllData();

  // Upload file to Firebase Storage
  Future<Either<MyError, String>> uploadFile({
    required String localPath,
    required String storagePath,
  });

  // Mark record as synced
  Future<MyError?> markAsSynced({
    required String tableName,
    required String idColumn,
    required String recordId,
  });

  // Update sync error
  Future<MyError?> updateSyncError({
    required String tableName,
    required String idColumn,
    required String recordId,
    required String error,
  });

  // Force delete record
  Future<MyError?> forceDeleteRecord({
    required String tableName,
    required String idColumn,
    required String recordId,
  });

  Future<Either<MyError, Map<String, int>>> getAllUnsyncedCounts();

  // NEW: Download all Firebase data
  Stream<DownloadProgress> downloadAllFirebaseData(String userId);

  // NEW: Check if user has Firebase data
  Future<bool> checkUserHasFirestoreData(String userId);

  // NEW: Clear all local data
  Future<MyError?> clearAllLocalData();

  // NEW: Get unsynced record details for logout warning
  Future<Either<MyError, Map<String, List<String>>>> getUnsyncedRecordDetails();
}

// Sync Progress Model
class SyncProgress {
  final String currentCollection;
  final int totalRecords;
  final int syncedRecords;
  final double percentage;
  final SyncStatus status;
  final String? errorMessage;
  final String? failedRecordId;

  SyncProgress({
    required this.currentCollection,
    required this.totalRecords,
    required this.syncedRecords,
    required this.percentage,
    required this.status,
    this.errorMessage,
    this.failedRecordId,
  });

  SyncProgress copyWith({
    String? currentCollection,
    int? totalRecords,
    int? syncedRecords,
    double? percentage,
    SyncStatus? status,
    String? errorMessage,
    String? failedRecordId,
  }) {
    return SyncProgress(
      currentCollection: currentCollection ?? this.currentCollection,
      totalRecords: totalRecords ?? this.totalRecords,
      syncedRecords: syncedRecords ?? this.syncedRecords,
      percentage: percentage ?? this.percentage,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      failedRecordId: failedRecordId ?? this.failedRecordId,
    );
  }
}

enum SyncStatus {
  idle,
  preparingSync,
  syncingInterestProfiles,
  syncingJournals,
  syncingNotes,
  syncingTrustedContacts,
  syncingWakeWords,
  syncingEvidence,
  syncingSosHistory,
  completed,
  error,
  networkError,
}

// NEW: Download Progress Model
class DownloadProgress {
  final String currentCollection;
  final int totalRecords;
  final int downloadedRecords;
  final double percentage;
  final DownloadStatus status;
  final String? errorMessage;

  DownloadProgress({
    required this.currentCollection,
    required this.totalRecords,
    required this.downloadedRecords,
    required this.percentage,
    required this.status,
    this.errorMessage,
  });
}

enum DownloadStatus {
  idle,
  checking,
  downloadingInterestProfiles,
  downloadingJournals,
  downloadingNotes,
  downloadingTrustedContacts,
  downloadingWakeWords,
  downloadingEvidence,
  downloadingSosHistory,
  completed,
  error,
}
