import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_message_entity.dart';
import '../entities/evidence_entity.dart';
import '../entities/sos_entity.dart';
import '../repositories/ai_local_repository.dart';

class DeleteEvidenceUseCase implements MyUseCase<Failure?, String> {
  final AiLocalRepository repository;

  DeleteEvidenceUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.deleteEvidence(param);
  }
}

class DeleteSosUseCase implements MyUseCase<Failure?, String> {
  final AiLocalRepository repository;

  DeleteSosUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.deleteSos(param);
  }
}

class GetAllEvidenceUseCase
    implements MyUseCase<Either<Failure, List<EvidenceEntity>>, dynamic> {
  final AiLocalRepository repository;

  GetAllEvidenceUseCase(this.repository);

  @override
  Future<Either<Failure, List<EvidenceEntity>>> call({required dynamic param}) {
    return repository.getAllEvidence();
  }
}

class GetAllSosUseCase
    implements MyUseCase<Either<Failure, List<SosEntity>>, dynamic> {
  final AiLocalRepository repository;

  GetAllSosUseCase(this.repository);

  @override
  Future<Either<Failure, List<SosEntity>>> call({required dynamic param}) {
    return repository.getAllSos();
  }
}

class DeleteMessageUseCase implements MyUseCase<void, String> {
  final AiLocalRepository repository;

  DeleteMessageUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call({required String param}) {
    return repository.deleteMessage(param);
  }
}

class GetMessagesUseCase
    implements MyUseCase<Either<Failure, List<AiMessageEntity>>, String> {
  final AiLocalRepository repository;

  GetMessagesUseCase(this.repository);

  @override
  Future<Either<Failure, List<AiMessageEntity>>> call({required String param}) {
    return repository.getMessagesByProfile(param);
  }
}
