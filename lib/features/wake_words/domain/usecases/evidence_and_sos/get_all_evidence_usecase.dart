// lib/features/wake_words/domain/usecases/evidence_and_sos/get_all_evidence_usecase.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/errors/failures.dart';
import '../../entities/evidence_entity.dart';
import '../../repositories/evidence_and_sos_repository.dart';

class GetAllEvidenceUseCase
    implements MyUseCase<Either<Failure, List<EvidenceEntity>>, dynamic> {
  final EvidenceAndSosRepository repository;

  GetAllEvidenceUseCase(this.repository);

  @override
  Future<Either<Failure, List<EvidenceEntity>>> call({required dynamic param}) {
    return repository.getAllEvidence();
  }
}
