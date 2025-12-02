// lib/features/ai_module/domain/repositories/analytics_repository.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/analytics_summary_entity.dart';

abstract class AnalyticsRepository {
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

  /// Invalidate cached summaries for a profile
  Future<Either<Failure, void>> invalidateSummaries(String interestProfileId);
}
