// lib/features/ai_module/data/repositories/ai_local_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/ai_message_entity.dart';
import '../../domain/entities/evidence_entity.dart';
import '../../domain/entities/sos_entity.dart';
import '../../domain/repositories/ai_local_repository.dart';
import '../datasources/ai_local_datasource.dart';
import '../models/ai_message_model.dart';
import '../models/gpt_analysis_model.dart';

class AiLocalRepositoryImpl implements AiLocalRepository {
  final AiLocalDatasource localDatasource;

  AiLocalRepositoryImpl({required this.localDatasource});

  @override
  Future<Either<Failure, List<AiMessageEntity>>> getMessagesByProfile(
    String interestProfileId,
  ) async {
    try {
      final messages = await localDatasource.getMessagesByProfile(
        interestProfileId,
      );

      return Right(messages.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMessage(String messageId) async {
    try {
      await localDatasource.deleteMessage(messageId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateMessage(AiMessageEntity message) async {
    try {
      final model = AiMessageModel(
        messageId: message.messageId,
        userId: message.userId,
        interestProfileId: message.interestProfileId,
        textContent: message.textContent,
        transcription: message.transcription,
        voicePath: message.voicePath,
        aiResponse: message.aiResponse as GptAnalysisModel?,
        waveForms: message.waveForms,
        isSynced: message.isSynced,
        timestamp: message.timestamp,
        status: message.status,
        syncError: message.syncError,
      );

      await localDatasource.updateMessage(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> invalidateSummaries(
    String interestProfileId,
  ) async {
    try {
      await localDatasource.markSummariesAsStale(interestProfileId);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<EvidenceEntity>>> getAllEvidence() async {
    final result = await localDatasource.getAllEvidence();

    return result.fold((failure) => Left(failure), (models) {
      final entities = <EvidenceEntity>[];

      for (final model in models) {
        final entityResult = model.toEntitySafe();
        if (entityResult.isLeft()) {
          return Left(
            entityResult.swap().getOrElse(() => CacheFailure('Mapping error')),
          );
        }
        entities.add(
          entityResult.getOrElse(() => throw StateError('unreachable')),
        );
      }

      return Right(entities);
    });
  }

  @override
  Future<Failure?> deleteEvidence(String evidenceId) {
    return localDatasource.deleteEvidence(evidenceId);
  }

  @override
  Future<Either<Failure, List<SosEntity>>> getAllSos() async {
    final result = await localDatasource.getAllSos();

    return result.fold((failure) => Left(failure), (models) {
      final entities = <SosEntity>[];

      for (final model in models) {
        final entityResult = model.toEntitySafe();
        if (entityResult.isLeft()) {
          return Left(
            entityResult.swap().getOrElse(() => CacheFailure('Mapping error')),
          );
        }
        entities.add(
          entityResult.getOrElse(() => throw StateError('unreachable')),
        );
      }

      return Right(entities);
    });
  }

  @override
  Future<Failure?> deleteSos(String sosId) {
    return localDatasource.deleteSos(sosId);
  }
}
