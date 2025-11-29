// lib/features/wake_words/domain/usecases/native/record_and_recognize_usecase.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/errors/failures.dart';
import '../../entities/recording_result_entity.dart';
import '../../repositories/wake_word_native_repository.dart';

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
