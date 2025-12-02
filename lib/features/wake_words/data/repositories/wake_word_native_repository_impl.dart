// lib/features/wake_words/data/repositories/wake_word_native_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/recording_result_entity.dart';
import '../../domain/entities/recording_status_entity.dart';
import '../../domain/entities/service_status_entity.dart';
import '../../domain/repositories/wake_word_native_repository.dart';
import '../datasources/wake_word_local_datasource.dart';
import '../datasources/wake_word_native_datasource.dart';
import '../models/service_config_model.dart';

class WakeWordNativeRepositoryImpl implements WakeWordNativeRepository {
  final WakeWordNativeDatasource nativeDatasource;
  final WakeWordLocalDatasource localDatasource;

  WakeWordNativeRepositoryImpl(this.nativeDatasource, this.localDatasource);

  @override
  Future<Failure?> startService(ServiceConfigModel service) async {
    // First check if there are any wake words
    final either = await localDatasource.getAll();
    final errOrOk = either.fold<Failure?>((failure) => failure, (models) {
      if (models.isEmpty) {
        return ValidationFailure('Please add at least one wake word first');
      }
      return null;
    });
    if (errOrOk != null) return errOrOk;

    return await nativeDatasource.startListeningService(service);
  }

  @override
  Future<Failure?> stopService() => nativeDatasource.stopListeningService();

  @override
  Future<Either<Failure, RecordingResultEntity>> recordAndRecognize() async {
    final either = await nativeDatasource.recordAndRecognize();
    return either.fold(
      (failure) => Left(failure),
      (model) => model.toEntitySafe().fold(
        (failure) => Left(failure),
        (entity) => Right(entity),
      ),
    );
  }

  @override
  Future<bool> isModelReady() => nativeDatasource.isModelReady();

  @override
  Future<Either<Failure, ServiceStatusEntity>> getServiceStatus() async {
    final either = await nativeDatasource.getServiceStatus();
    return either.fold(
      (failure) => Left(failure),
      (model) => model.toEntitySafe().fold(
        (failure) => Left(failure),
        (entity) => Right(entity),
      ),
    );
  }

  @override
  Future<Either<Failure, RecordingStatusEntity>> getRecordingStatus() async {
    final result = await nativeDatasource.getRecordingStatus();

    return result.fold(
      (failure) => Left(failure),
      (model) => model.toEntitySafe(),
    );
  }

  @override
  Future<Failure?> stopAndSaveRecording() {
    return nativeDatasource.stopAndSaveRecording();
  }
}
