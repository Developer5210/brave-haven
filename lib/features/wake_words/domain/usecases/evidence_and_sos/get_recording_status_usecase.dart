// lib/features/wake_words/domain/usecases/evidence_and_sos/get_recording_status_usecase.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/errors/failures.dart';
import '../../entities/recording_status_entity.dart';
import '../../repositories/evidence_and_sos_repository.dart';

class GetRecordingStatusUseCase
    implements MyUseCase<Either<Failure, RecordingStatusEntity>, dynamic> {
  final EvidenceAndSosRepository repository;

  GetRecordingStatusUseCase(this.repository);

  @override
  Future<Either<Failure, RecordingStatusEntity>> call({
    required dynamic param,
  }) {
    return repository.getRecordingStatus();
  }
}
