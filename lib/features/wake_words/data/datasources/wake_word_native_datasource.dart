// lib/features/wake_words/data/datasources/wake_word_native_datasource.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/recording_result_model.dart';
import '../models/recording_status_model.dart';
import '../models/service_config_model.dart';
import '../models/service_status_model.dart';

abstract class WakeWordNativeDatasource {
  Future<bool> isModelReady();

  Future<Either<Failure, RecordingResultModel>> recordAndRecognize();

  Future<Failure?> startListeningService(ServiceConfigModel service);

  Future<Failure?> stopListeningService();

  Future<Either<Failure, ServiceStatusModel>> getServiceStatus();

  Future<Either<Failure, RecordingStatusModel>> getRecordingStatus();

  Future<Failure?> stopAndSaveRecording();
}
