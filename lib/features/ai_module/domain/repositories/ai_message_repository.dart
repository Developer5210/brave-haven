// lib/features/ai_module/domain/repositories/ai_message_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/ai_message_entity.dart';

abstract class AiMessageRepository {
  /// Analyze text message and save to database
  /// NEW: Requires profile data (name, flags)
  Future<Either<Failure, AiMessageEntity>> analyzeAndSaveTextMessage({
    required String text,
    required String interestProfileId,
    required String userId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  });

  /// Analyze voice message and save to database
  /// NEW: Requires profile data (name, flags)
  Future<Either<Failure, AiMessageEntity>> analyzeAndSaveVoiceMessage({
    required String audioPath,
    required String interestProfileId,
    required String userId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    List<double>? waveForms,
  });

  /// Retry failed message
  /// NEW: Requires profile data for retry
  Future<Either<Failure, AiMessageEntity>> retryMessage({
    required AiMessageEntity message,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
  });

  /// Get all messages for a profile
  Future<Either<Failure, List<AiMessageEntity>>> getMessagesByProfile(
    String interestProfileId,
  );

  /// Delete message
  Future<Either<Failure, void>> deleteMessage(String messageId);

  /// Update message (e.g., status change)
  Future<Either<Failure, void>> updateMessage(AiMessageEntity message);
}
