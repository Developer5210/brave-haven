//

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/safety_word_model.dart';
import '../../data/models/service_config_model.dart';
import '../entities/recording_result_entity.dart';
import '../entities/recording_status_entity.dart';
import '../entities/safety_word_entity.dart';
import '../entities/service_status_entity.dart';

abstract class SafetyWordsRepository {
  Future<bool> isModelReady();

  /// Safe Words
  Future<Either<Failure, SafetyWordRecordingResultEntity>> recordAndRecognize();

  Future<Failure?> saveSafetyWord(SafetyWordModel model);

  Future<Failure?> deleteSafetyWord(String safetyWordId);

  Future<Either<Failure, List<SafetyWordEntity>>> getAllSafetyWords();

  ///Background Service
  Future<Failure?> startService(ServiceConfigModel service);

  Future<Failure?> stopService();

  Future<Either<Failure, ServiceStatusEntity>> getServiceStatus();

  Future<Either<Failure, RecordingStatusEntity>> getRecordingStatus();

  Future<Failure?> stopAndSaveRecording();
}
