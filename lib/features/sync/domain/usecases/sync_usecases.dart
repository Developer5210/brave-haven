import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/sync_repository.dart';

// ========== Replace User ID Placeholders ==========
class ReplaceUserIdPlaceholdersUseCase implements MyUseCase<MyError?, String> {
  @override
  Future<MyError?> call({required String param}) {
    return sl<SyncRepository>().replaceUserIdPlaceholders(param);
  }
}

// ========== Sync All Data ==========
class SyncAllDataUseCase implements MyUseCase<Stream<SyncProgress>, dynamic> {
  @override
  Future<Stream<SyncProgress>> call({required dynamic param}) async {
    return sl<SyncRepository>().syncAllData();
  }
}

// ========== Force Delete Record ==========
class ForceDeleteRecordParams {
  final String tableName;
  final String idColumn;
  final String recordId;

  ForceDeleteRecordParams({
    required this.tableName,
    required this.idColumn,
    required this.recordId,
  });
}

class ForceDeleteRecordUseCase
    implements MyUseCase<MyError?, ForceDeleteRecordParams> {
  @override
  Future<MyError?> call({required ForceDeleteRecordParams param}) {
    return sl<SyncRepository>().forceDeleteRecord(
      tableName: param.tableName,
      idColumn: param.idColumn,
      recordId: param.recordId,
    );
  }
}

class GetUnsyncedCountsUseCase
    implements MyUseCase<Either<MyError, Map<String, int>>, void> {
  GetUnsyncedCountsUseCase();

  @override
  Future<Either<MyError, Map<String, int>>> call({void param}) {
    return sl<SyncRepository>().getAllUnsyncedCounts();
  }
}

// sync_usecases.dart (add to existing file)

// ========== Download All Firebase Data ==========
class DownloadAllFirebaseDataUseCase
    implements MyUseCase<Stream<DownloadProgress>, String> {
  @override
  Future<Stream<DownloadProgress>> call({required String param}) async {
    return sl<SyncRepository>().downloadAllFirebaseData(param);
  }
}

// ========== Check User Has Firestore Data ==========
class CheckUserHasFirestoreDataUseCase implements MyUseCase<bool, String> {
  @override
  Future<bool> call({required String param}) {
    return sl<SyncRepository>().checkUserHasFirestoreData(param);
  }
}

// ========== Clear All Local Data ==========
class ClearAllLocalDataUseCase implements MyUseCase<MyError?, dynamic> {
  @override
  Future<MyError?> call({required dynamic param}) {
    return sl<SyncRepository>().clearAllLocalData();
  }
}

// ========== Get Unsynced Record Details ==========
class GetUnsyncedRecordDetailsUseCase
    implements MyUseCase<Either<MyError, Map<String, List<String>>>, dynamic> {
  @override
  Future<Either<MyError, Map<String, List<String>>>> call({
    required dynamic param,
  }) {
    return sl<SyncRepository>().getUnsyncedRecordDetails();
  }
}
