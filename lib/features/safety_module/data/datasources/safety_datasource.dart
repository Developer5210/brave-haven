//

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../models/recording_result_model.dart';
import '../models/recording_status_model.dart';
import '../models/safety_word_model.dart';
import '../models/service_config_model.dart';
import '../models/service_status_model.dart';

abstract class SafetyWordsDatasource {
  Future<bool> isModelReady();

  /// Safe Words
  Future<Either<Failure, SafeWordRecordingResultModel>> recordAndRecognize();

  Future<Failure?> saveSafetyWord(SafetyWordModel model);

  Future<Failure?> deleteSafetyWord(String safetyWordId);

  Future<Either<Failure, List<SafetyWordModel>>> getAllSafetyWords();

  Future<Failure?> updateEvidenceWithLocalPath(
    String evidenceId,
    String localPath,
  );

  ///Background Service
  Future<Failure?> startListeningService(ServiceConfigModel service);

  Future<Failure?> stopListeningService();

  Future<Either<Failure, ServiceStatusModel>> getServiceStatus();

  Future<Either<Failure, RecordingStatusModel>> getRecordingStatus();

  Future<Failure?> stopAndSaveRecording();
}
