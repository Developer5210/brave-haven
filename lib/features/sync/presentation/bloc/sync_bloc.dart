// sync_bloc.dart

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator.dart';
import '../../../profile/data/models/profile_model.dart';
import '../../../profile/domain/usecases/auth_usecases.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../domain/repositories/sync_repository.dart';
import '../../domain/usecases/sync_usecases.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  StreamSubscription? _syncSubscription;
  StreamSubscription? _downloadSubscription; // NEW

  SyncBloc() : super(SyncInitial()) {
    on<StartSyncEvent>(_onStartSync);
    on<RetrySyncEvent>(_onRetrySync);
    on<ForceDeleteAndContinueEvent>(_onForceDeleteAndContinue);
    on<CancelSyncEvent>(_onCancelSync);
    on<LoadSyncStatusEvent>(_onLoadSyncStatus);
    on<StartDownloadEvent>(_onStartDownload); // NEW
    on<RetryDownloadEvent>(_onRetryDownload); // NEW
  }

  Future<void> _onLoadSyncStatus(
    LoadSyncStatusEvent event,
    Emitter<SyncState> emit,
  ) async {
    final result = await sl<GetUnsyncedCountsUseCase>().call(param: null);

    result.fold(
      (error) => emit(
        SyncError(message: error.message, currentCollection: 'Status Check'),
      ),
      (counts) => emit(SyncStatusLoaded(unsyncedCounts: counts)),
    );
  }

  // NEW: Start Download
  Future<void> _onStartDownload(
    StartDownloadEvent event,
    Emitter<SyncState> emit,
  ) async {
    await _downloadSubscription?.cancel();
    _downloadSubscription = null;

    emit(
      DownloadInProgress(
        currentCollection: 'Preparing download...',
        totalRecords: 0,
        downloadedRecords: 0,
        percentage: 0,
        status: DownloadStatus.checking,
      ),
    );

    final downloadStream = await sl<DownloadAllFirebaseDataUseCase>().call(
      param: event.userId,
    );

    try {
      await for (final progress in downloadStream) {
        if (emit.isDone) break;

        if (progress.status == DownloadStatus.completed) {
          // Mark user as downloaded
          final userResult = await sl<MyGetUserUC>().call(param: null);
          userResult.fold((error) => null, (user) async {
            final updatedUser = MyUserModel.fromEntity(
              user,
            ).copyWith(downloaded: true);
            await sl<MySaveOrUpdateUserUC>().call(param: updatedUser);
          });

          emit(DownloadCompleted());
        } else if (progress.status == DownloadStatus.error) {
          emit(
            DownloadError(message: progress.errorMessage ?? 'Download failed'),
          );
        } else {
          emit(
            DownloadInProgress(
              currentCollection: progress.currentCollection,
              totalRecords: progress.totalRecords,
              downloadedRecords: progress.downloadedRecords,
              percentage: progress.percentage,
              status: progress.status,
            ),
          );
        }
      }
    } catch (error) {
      if (!emit.isDone) {
        emit(DownloadError(message: error.toString()));
      }
    }
  }

  // NEW: Retry Download
  Future<void> _onRetryDownload(
    RetryDownloadEvent event,
    Emitter<SyncState> emit,
  ) async {
    add(StartDownloadEvent(userId: event.userId));
  }

  Future<void> _onStartSync(
    StartSyncEvent event,
    Emitter<SyncState> emit,
  ) async {
    await _syncSubscription?.cancel();
    _syncSubscription = null;

    final userId = await sl<GetCurrentUserIdUseCase>().call(param: null);

    if (userId == null) {
      emit(
        SyncError(message: 'Please login to sync', currentCollection: 'Auth'),
      );
      return;
    }

    emit(
      SyncInProgress(
        currentCollection: 'Preparing...',
        totalRecords: 0,
        syncedRecords: 0,
        percentage: 0,
        status: SyncStatus.preparingSync,
      ),
    );

    final replaceError = await sl<ReplaceUserIdPlaceholdersUseCase>().call(
      param: userId,
    );

    if (replaceError != null) {
      emit(
        SyncError(
          message: replaceError.message,
          currentCollection: 'Preparation',
        ),
      );
      return;
    }

    final syncStream = await sl<SyncAllDataUseCase>().call(param: null);

    try {
      await for (final progress in syncStream) {
        if (emit.isDone) break;

        if (progress.status == SyncStatus.completed) {
          emit(SyncCompleted());
        } else if (progress.status == SyncStatus.error ||
            progress.status == SyncStatus.networkError) {
          emit(
            SyncError(
              message: progress.errorMessage ?? 'Sync failed',
              failedRecordId: progress.failedRecordId,
              currentCollection: progress.currentCollection,
              isNetworkError: progress.status == SyncStatus.networkError,
            ),
          );
        } else {
          emit(
            SyncInProgress(
              currentCollection: progress.currentCollection,
              totalRecords: progress.totalRecords,
              syncedRecords: progress.syncedRecords,
              percentage: progress.percentage,
              status: progress.status,
            ),
          );
        }
      }
    } catch (error) {
      if (!emit.isDone) {
        emit(
          SyncError(message: error.toString(), currentCollection: 'Unknown'),
        );
      }
    }
  }

  Future<void> _onRetrySync(
    RetrySyncEvent event,
    Emitter<SyncState> emit,
  ) async {
    add(StartSyncEvent());
  }

  Future<void> _onForceDeleteAndContinue(
    ForceDeleteAndContinueEvent event,
    Emitter<SyncState> emit,
  ) async {
    emit(
      SyncInProgress(
        currentCollection: 'Deleting record...',
        totalRecords: 0,
        syncedRecords: 0,
        percentage: 0,
        status: SyncStatus.preparingSync,
      ),
    );

    final error = await sl<ForceDeleteRecordUseCase>().call(
      param: ForceDeleteRecordParams(
        tableName: event.tableName,
        idColumn: event.idColumn,
        recordId: event.recordId,
      ),
    );

    if (error != null) {
      emit(
        SyncError(
          message: 'Failed to delete record: ${error.message}',
          currentCollection: event.tableName,
        ),
      );
      return;
    }

    add(StartSyncEvent());
  }

  Future<void> _onCancelSync(
    CancelSyncEvent event,
    Emitter<SyncState> emit,
  ) async {
    await _syncSubscription?.cancel();
    await _downloadSubscription?.cancel(); // NEW
    emit(SyncCanceled());
  }

  @override
  Future<void> close() {
    _syncSubscription?.cancel();
    _downloadSubscription?.cancel(); // NEW
    return super.close();
  }
}
