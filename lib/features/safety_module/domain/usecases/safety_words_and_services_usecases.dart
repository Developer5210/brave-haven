//

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/safety_word_model.dart';
import '../../data/models/service_config_model.dart';
import '../entities/recording_result_entity.dart';
import '../entities/recording_status_entity.dart';
import '../entities/safety_word_entity.dart';
import '../entities/service_status_entity.dart';
import '../repositories/safety_repository.dart';

class CheckModelReadyUseCase implements MyUseCase<bool, dynamic> {
  final SafetyWordsRepository repository;

  CheckModelReadyUseCase(this.repository);

  @override
  Future<bool> call({required dynamic param}) {
    return repository.isModelReady();
  }
}

class RecordAndRecognizeUseCase
    implements
        MyUseCase<Either<Failure, SafetyWordRecordingResultEntity>, dynamic> {
  final SafetyWordsRepository repository;

  RecordAndRecognizeUseCase(this.repository);

  @override
  Future<Either<Failure, SafetyWordRecordingResultEntity>> call({
    required dynamic param,
  }) {
    return repository.recordAndRecognize();
  }
}

class DeleteSafetyWordUseCase implements MyUseCase<Failure?, String> {
  final SafetyWordsRepository repository;

  DeleteSafetyWordUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.deleteSafetyWord(param);
  }
}

class GetAllSafetyWordsUseCase
    implements MyUseCase<Either<Failure, List<SafetyWordEntity>>, dynamic> {
  final SafetyWordsRepository repository;

  GetAllSafetyWordsUseCase(this.repository);

  @override
  Future<Either<Failure, List<SafetyWordEntity>>> call({
    required dynamic param,
  }) {
    return repository.getAllSafetyWords();
  }
}

class SaveSafetyWordUseCase implements MyUseCase<Failure?, SafetyWordModel> {
  final SafetyWordsRepository repository;

  SaveSafetyWordUseCase(this.repository);

  @override
  Future<Failure?> call({required SafetyWordModel param}) {
    return repository.saveSafetyWord(param);
  }
}

class GetServiceStatusUseCase
    implements MyUseCase<Either<Failure, ServiceStatusEntity>, dynamic> {
  final SafetyWordsRepository repository;

  GetServiceStatusUseCase(this.repository);

  @override
  Future<Either<Failure, ServiceStatusEntity>> call({required dynamic param}) {
    return repository.getServiceStatus();
  }
}

class StartServiceUseCase implements MyUseCase<Failure?, ServiceConfigModel> {
  final SafetyWordsRepository repository;

  StartServiceUseCase(this.repository);

  @override
  Future<Failure?> call({required ServiceConfigModel param}) {
    return repository.startService(param);
  }
}

class GetRecordingStatusUseCase
    implements MyUseCase<Either<Failure, RecordingStatusEntity>, dynamic> {
  final SafetyWordsRepository repository;

  GetRecordingStatusUseCase(this.repository);

  @override
  Future<Either<Failure, RecordingStatusEntity>> call({
    required dynamic param,
  }) {
    return repository.getRecordingStatus();
  }
}

class SaveRecordingUseCase implements MyUseCase<Failure?, NoParams> {
  final SafetyWordsRepository repository;

  SaveRecordingUseCase(this.repository);

  @override
  Future<Failure?> call({required NoParams param}) {
    return repository.stopAndSaveRecording();
  }
}

class StopServiceUseCase implements MyUseCase<Failure?, dynamic> {
  final SafetyWordsRepository repository;

  StopServiceUseCase(this.repository);

  @override
  Future<Failure?> call({required dynamic param}) {
    return repository.stopService();
  }
}
