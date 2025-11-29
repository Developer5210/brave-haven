// lib/features/wake_words/domain/usecases/evidence_and_sos/get_all_sos_usecase.dart

import 'package:app/core/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

import '../../../../../core/errors/failures.dart';
import '../../entities/sos_entity.dart';
import '../../repositories/evidence_and_sos_repository.dart';

class GetAllSosUseCase
    implements MyUseCase<Either<Failure, List<SosEntity>>, dynamic> {
  final EvidenceAndSosRepository repository;

  GetAllSosUseCase(this.repository);

  @override
  Future<Either<Failure, List<SosEntity>>> call({required dynamic param}) {
    return repository.getAllSos();
  }
}
