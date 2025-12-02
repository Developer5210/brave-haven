// lib/features/wake_words/domain/repositories/wake_word_native_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/service_config_model.dart';
import '../entities/recording_result_entity.dart';
import '../entities/recording_status_entity.dart';
import '../entities/service_status_entity.dart';

abstract class WakeWordNativeRepository {
  Future<Failure?> startService(ServiceConfigModel service);

  Future<Failure?> stopService();

  Future<Either<Failure, RecordingResultEntity>> recordAndRecognize();

  Future<bool> isModelReady();

  Future<Either<Failure, ServiceStatusEntity>> getServiceStatus();

  Future<Either<Failure, RecordingStatusEntity>> getRecordingStatus();

  Future<Failure?> stopAndSaveRecording();
}
