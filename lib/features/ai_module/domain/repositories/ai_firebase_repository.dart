// lib/features/ai_module/domain/repositories/ai_firebase_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/ai_message_entity.dart';
import '../entities/analytics_summary_entity.dart';

abstract class AiFirebaseRepository {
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

  /// Get analytics summary (from cache or generate new)
  /// NEW: Requires profile data (name, flags)
  Future<Either<Failure, AnalyticsSummaryEntity>> getAnalyticsSummary({
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required TimeFilter timeFilter,
    bool forceRefresh = false,
  });
}
