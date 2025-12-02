// lib/features/wake_words/domain/usecases/wake_word_local_usecases.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/models/wake_word_model.dart';
import '../entities/evidence_entity.dart';
import '../entities/sos_entity.dart';
import '../entities/wake_word_entity.dart';
import '../repositories/wake_word_local_repository.dart';

class DeleteEvidenceUseCase implements MyUseCase<Failure?, String> {
  final WakeWordLocalRepository repository;

  DeleteEvidenceUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.deleteEvidence(param);
  }
}

class DeleteSosUseCase implements MyUseCase<Failure?, String> {
  final WakeWordLocalRepository repository;

  DeleteSosUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.deleteSos(param);
  }
}

class GetAllEvidenceUseCase
    implements MyUseCase<Either<Failure, List<EvidenceEntity>>, dynamic> {
  final WakeWordLocalRepository repository;

  GetAllEvidenceUseCase(this.repository);

  @override
  Future<Either<Failure, List<EvidenceEntity>>> call({required dynamic param}) {
    return repository.getAllEvidence();
  }
}

class GetAllSosUseCase
    implements MyUseCase<Either<Failure, List<SosEntity>>, dynamic> {
  final WakeWordLocalRepository repository;

  GetAllSosUseCase(this.repository);

  @override
  Future<Either<Failure, List<SosEntity>>> call({required dynamic param}) {
    return repository.getAllSos();
  }
}

class DeleteWakeWordUseCase implements MyUseCase<Failure?, String> {
  final WakeWordLocalRepository repository;

  DeleteWakeWordUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.delete(param);
  }
}

class GetAllWakeWordsUseCase
    implements MyUseCase<Either<Failure, List<WakeWordEntity>>, dynamic> {
  final WakeWordLocalRepository repository;

  GetAllWakeWordsUseCase(this.repository);

  @override
  Future<Either<Failure, List<WakeWordEntity>>> call({required dynamic param}) {
    return repository.getAll();
  }
}

class SaveWakeWordUseCase implements MyUseCase<Failure?, WakeWordModel> {
  final WakeWordLocalRepository repository;

  SaveWakeWordUseCase(this.repository);

  @override
  Future<Failure?> call({required WakeWordModel param}) {
    return repository.save(param);
  }
}
