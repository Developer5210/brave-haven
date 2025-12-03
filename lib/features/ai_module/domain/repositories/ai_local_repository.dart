// lib/features/ai_module/domain/repositories/ai_local_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/ai_message_entity.dart';
import '../entities/evidence_entity.dart';
import '../entities/sos_entity.dart';

abstract class AiLocalRepository {
  /// Get all messages for a profile
  Future<Either<Failure, List<AiMessageEntity>>> getMessagesByProfile(
    String interestProfileId,
  );

  /// Delete message
  Future<Either<Failure, void>> deleteMessage(String messageId);

  /// Update message (e.g., status change)
  Future<Either<Failure, void>> updateMessage(AiMessageEntity message);

  /// Invalidate cached summaries for a profile
  Future<Either<Failure, void>> invalidateSummaries(String interestProfileId);

  Future<Either<Failure, List<EvidenceEntity>>> getAllEvidence();

  Future<Failure?> deleteEvidence(String evidenceId);

  Future<Either<Failure, List<SosEntity>>> getAllSos();

  Future<Failure?> deleteSos(String sosId);
}
