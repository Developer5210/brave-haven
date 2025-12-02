// lib/features/ai_module/domain/entities/analytics_summary_entity.dart

/// Analytics summary entity
class AnalyticsSummaryEntity {
  final String summaryId;
  final String interestProfileId;
  final TimeFilter timeFilter;
  final String overview;
  final List<String> keyPatterns;
  final String concerningMoments;
  final String positiveMoments;
  final String emotionalArc;
  final String gentleReflection;
  final int messageCount;
  final DateTime generatedAt;
  final bool isStale;

  const AnalyticsSummaryEntity({
    required this.summaryId,
    required this.interestProfileId,
    required this.timeFilter,
    required this.overview,
    required this.keyPatterns,
    required this.concerningMoments,
    required this.positiveMoments,
    required this.emotionalArc,
    required this.gentleReflection,
    required this.messageCount,
    required this.generatedAt,
    required this.isStale,
  });
}

enum TimeFilter {
  week,
  month,
  overall;

  static TimeFilter fromString(String value) {
    switch (value.toLowerCase()) {
      case 'week':
        return TimeFilter.week;
      case 'month':
        return TimeFilter.month;
      case 'overall':
        return TimeFilter.overall;
      default:
        return TimeFilter.overall;
    }
  }

  String toDisplayString() {
    switch (this) {
      case TimeFilter.week:
        return 'Last Week';
      case TimeFilter.month:
        return 'Last Month';
      case TimeFilter.overall:
        return 'Overall';
    }
  }
}
