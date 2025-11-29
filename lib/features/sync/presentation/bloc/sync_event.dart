// sync_event.dart

abstract class SyncEvent {}

class StartSyncEvent extends SyncEvent {}

class RetrySyncEvent extends SyncEvent {}

class ForceDeleteAndContinueEvent extends SyncEvent {
  final String tableName;
  final String idColumn;
  final String recordId;

  ForceDeleteAndContinueEvent({
    required this.tableName,
    required this.idColumn,
    required this.recordId,
  });
}

class CancelSyncEvent extends SyncEvent {}

class LoadSyncStatusEvent extends SyncEvent {}

// NEW: Download Events
class StartDownloadEvent extends SyncEvent {
  final String userId;

  StartDownloadEvent({required this.userId});
}

class RetryDownloadEvent extends SyncEvent {
  final String userId;

  RetryDownloadEvent({required this.userId});
}
