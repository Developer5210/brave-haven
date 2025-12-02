// lib/features/wake_words/domain/usecases/wake_word_native_usecases.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/service_config_model.dart';
import '../entities/recording_result_entity.dart';
import '../entities/recording_status_entity.dart';
import '../entities/service_status_entity.dart';
import '../repositories/wake_word_native_repository.dart';

class CheckModelReadyUseCase implements MyUseCase<bool, dynamic> {
  final WakeWordNativeRepository repository;

  CheckModelReadyUseCase(this.repository);

  @override
  Future<bool> call({required dynamic param}) {
    return repository.isModelReady();
  }
}

class GetServiceStatusUseCase
    implements MyUseCase<Either<Failure, ServiceStatusEntity>, dynamic> {
  final WakeWordNativeRepository repository;

  GetServiceStatusUseCase(this.repository);

  @override
  Future<Either<Failure, ServiceStatusEntity>> call({required dynamic param}) {
    return repository.getServiceStatus();
  }
}

class RecordAndRecognizeUseCase
    implements MyUseCase<Either<Failure, RecordingResultEntity>, dynamic> {
  final WakeWordNativeRepository repository;

  RecordAndRecognizeUseCase(this.repository);

  @override
  Future<Either<Failure, RecordingResultEntity>> call({
    required dynamic param,
  }) {
    return repository.recordAndRecognize();
  }
}

class StartServiceUseCase implements MyUseCase<Failure?, ServiceConfigModel> {
  final WakeWordNativeRepository repository;

  StartServiceUseCase(this.repository);

  @override
  Future<Failure?> call({required ServiceConfigModel param}) {
    return repository.startService(param);
  }
}

class GetRecordingStatusUseCase
    implements MyUseCase<Either<Failure, RecordingStatusEntity>, dynamic> {
  final WakeWordNativeRepository repository;

  GetRecordingStatusUseCase(this.repository);

  @override
  Future<Either<Failure, RecordingStatusEntity>> call({
    required dynamic param,
  }) {
    return repository.getRecordingStatus();
  }
}

class SaveRecordingUseCase implements MyUseCase<Failure?, NoParams> {
  final WakeWordNativeRepository repository;

  SaveRecordingUseCase(this.repository);

  @override
  Future<Failure?> call({required NoParams param}) {
    return repository.stopAndSaveRecording();
  }
}

class StopServiceUseCase implements MyUseCase<Failure?, dynamic> {
  final WakeWordNativeRepository repository;

  StopServiceUseCase(this.repository);

  @override
  Future<Failure?> call({required dynamic param}) {
    return repository.stopService();
  }
}
