// lib/features/ai_module/data/repositories/analytics_repository_impl.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/analytics_summary_entity.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../datasources/ai_firebase_datasource.dart';
import '../datasources/ai_local_datasource.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final AiFirebaseDatasource firebaseDatasource;
  final AiLocalDatasource localDatasource;

  AnalyticsRepositoryImpl({
    required this.firebaseDatasource,
    required this.localDatasource,
  });

  @override
  Future<Either<Failure, AnalyticsSummaryEntity>> getAnalyticsSummary({
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required TimeFilter timeFilter,
    bool forceRefresh = false,
  }) async {
    try {
      // Check cache first (unless force refresh)
      if (!forceRefresh) {
        final cached = await localDatasource.getAnalyticsSummary(
          interestProfileId: interestProfileId,
          timeFilter: timeFilter,
        );

        if (cached != null && !cached.isStale) {
          return Right(cached.toEntity());
        }
      }

      // Load messages for the time filter
      final messages = await localDatasource.getMessagesForTimeFilter(
        interestProfileId: interestProfileId,
        timeFilter: timeFilter,
      );

      // Limit to last 1000 messages
      final limitedMessages = messages.length > 1000
          ? messages.sublist(messages.length - 1000)
          : messages;

      // Convert to format expected by Firebase Function
      final messagesFormatted = limitedMessages.map((msg) {
        return {
          'text': msg.textContent,
          'timestamp': msg.timestamp.toIso8601String(),
          'ai_response': msg.aiResponse != null
              ? {
                  'concern_level': msg.aiResponse!.concernLevel.name,
                  'flags_mentioned': {
                    'red': msg.aiResponse!.flagsDetected.red,
                    'green': msg.aiResponse!.flagsDetected.green,
                  },
                }
              : null,
        };
      }).toList();

      // Generate new summary from Firebase
      final summary = await firebaseDatasource.generateAnalyticsSummary(
        interestProfileId: interestProfileId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        timeFilter: timeFilter,
        messages: messagesFormatted,
      );

      // Save to cache
      await localDatasource.saveAnalyticsSummary(summary);

      return Right(summary.toEntity());
    } catch (e) {
      // Fallback to stale cache if available
      try {
        final cached = await localDatasource.getAnalyticsSummary(
          interestProfileId: interestProfileId,
          timeFilter: timeFilter,
        );

        if (cached != null) {
          return Right(cached.toEntity());
        }
      } catch (_) {
        // Ignore cache errors
      }

      return Left(ServerFailure(e.toString()));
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
}
