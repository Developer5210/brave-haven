// sync_state.dart

import '../../domain/repositories/sync_repository.dart';

abstract class SyncState {}

class SyncInitial extends SyncState {}

class SyncStatusLoaded extends SyncState {
  final Map<String, int> unsyncedCounts;

  SyncStatusLoaded({required this.unsyncedCounts});
}

class SyncInProgress extends SyncState {
  final String currentCollection;
  final int totalRecords;
  final int syncedRecords;
  final double percentage;
  final SyncStatus status;

  SyncInProgress({
    required this.currentCollection,
    required this.totalRecords,
    required this.syncedRecords,
    required this.percentage,
    required this.status,
  });
}

class SyncCompleted extends SyncState {
  final String message;

  SyncCompleted({this.message = 'All data synced successfully!'});
}

class SyncError extends SyncState {
  final String message;
  final String? failedRecordId;
  final String currentCollection;
  final bool isNetworkError;

  SyncError({
    required this.message,
    this.failedRecordId,
    required this.currentCollection,
    this.isNetworkError = false,
  });
}

class SyncCanceled extends SyncState {}

// NEW: Download States
class DownloadInProgress extends SyncState {
  final String currentCollection;
  final int totalRecords;
  final int downloadedRecords;
  final double percentage;
  final DownloadStatus status;

  DownloadInProgress({
    required this.currentCollection,
    required this.totalRecords,
    required this.downloadedRecords,
    required this.percentage,
    required this.status,
  });
}

class DownloadCompleted extends SyncState {
  final String message;

  DownloadCompleted({this.message = 'All data downloaded successfully!'});
}

class DownloadError extends SyncState {
  final String message;

  DownloadError({required this.message});
}
