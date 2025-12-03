//

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/recording_result_entity.dart';
import '../../domain/entities/recording_status_entity.dart';
import '../../domain/entities/safety_word_entity.dart';
import '../../domain/entities/service_status_entity.dart';
import '../../domain/repositories/safety_repository.dart';
import '../datasources/safety_datasource.dart';
import '../models/safety_word_model.dart';
import '../models/service_config_model.dart';

class SafetyWordsRepositoryImpl implements SafetyWordsRepository {
  final SafetyWordsDatasource _datasource;

  SafetyWordsRepositoryImpl(this._datasource);

  @override
  Future<bool> isModelReady() => _datasource.isModelReady();

  /// Safe Words

  @override
  Future<Either<Failure, SafetyWordRecordingResultEntity>>
  recordAndRecognize() async {
    final either = await _datasource.recordAndRecognize();
    return either.fold(
      (failure) => Left(failure),
      (model) => model.toEntitySafe().fold(
        (failure) => Left(failure),
        (entity) => Right(entity),
      ),
    );
  }

  @override
  Future<Failure?> saveSafetyWord(SafetyWordModel model) async {
    return await _datasource.saveSafetyWord(model);
  }

  @override
  Future<Failure?> deleteSafetyWord(String safetyWordId) =>
      _datasource.deleteSafetyWord(safetyWordId);

  @override
  Future<Either<Failure, List<SafetyWordEntity>>> getAllSafetyWords() async {
    final either = await _datasource.getAllSafetyWords();
    return either.fold((failure) => Left(failure), (models) {
      final entities = <SafetyWordEntity>[];
      Failure? error;

      for (final model in models) {
        model.toEntitySafe().fold(
          (err) => error = err,
          (entity) => entities.add(entity),
        );
        if (error != null) {
          return Left(error!);
        }
      }
      return Right(entities);
    });
  }

  ///Background Service

  @override
  Future<Failure?> startService(ServiceConfigModel service) async {
    // First check if there are any safety words
    final either = await _datasource.getAllSafetyWords();
    final errOrOk = either.fold<Failure?>((failure) => failure, (models) {
      if (models.isEmpty) {
        return ValidationFailure('Please add at least one safety word first');
      }
      return null;
    });
    if (errOrOk != null) return errOrOk;

    return await _datasource.startListeningService(service);
  }

  @override
  Future<Failure?> stopService() => _datasource.stopListeningService();

  @override
  Future<Either<Failure, ServiceStatusEntity>> getServiceStatus() async {
    final either = await _datasource.getServiceStatus();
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
    final result = await _datasource.getRecordingStatus();

    return result.fold(
      (failure) => Left(failure),
      (model) => model.toEntitySafe(),
    );
  }

  @override
  Future<Failure?> stopAndSaveRecording() {
    return _datasource.stopAndSaveRecording();
  }
}
