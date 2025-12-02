// lib/features/ai_module/data/models/analytics_summary_model.dart

import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/entities/analytics_summary_entity.dart';

class AnalyticsSummaryModel extends AnalyticsSummaryEntity {
  const AnalyticsSummaryModel({
    required super.summaryId,
    required super.interestProfileId,
    required super.timeFilter,
    required super.overview,
    required super.keyPatterns,
    required super.concerningMoments,
    required super.positiveMoments,
    required super.emotionalArc,
    required super.gentleReflection,
    required super.messageCount,
    required super.generatedAt,
    required super.isStale,
  });

  /// From Firebase Function response
  factory AnalyticsSummaryModel.fromFirebaseResponse(
    Map<String, dynamic> json,
    String interestProfileId,
    TimeFilter timeFilter,
  ) {
    // ✅ Safely extract summary object
    final summaryData = json['summary'];
    final summary = summaryData is Map<String, dynamic>
        ? summaryData
        : (summaryData is Map
              ? Map<String, dynamic>.from(summaryData)
              : <String, dynamic>{});

    final messageCount = json['messageCount'] as int? ?? 0;
    final generatedAtStr = json['generatedAt'] as String?;
    final generatedAt = generatedAtStr != null
        ? DateTime.parse(generatedAtStr)
        : DateTime.now();

    return AnalyticsSummaryModel(
      summaryId: const Uuid().v4(),
      interestProfileId: interestProfileId,
      timeFilter: timeFilter,
      overview: summary['overview'] as String? ?? '',
      keyPatterns: _extractStringList(summary['key_patterns']),
      concerningMoments: summary['concerning_moments'] as String? ?? '',
      positiveMoments: summary['positive_moments'] as String? ?? '',
      emotionalArc: summary['emotional_arc'] as String? ?? '',
      gentleReflection: summary['gentle_reflection'] as String? ?? '',
      messageCount: messageCount,
      generatedAt: generatedAt,
      isStale: false,
    );
  }

  // Helper method to safely extract list of strings
  static List<String> _extractStringList(dynamic value) {
    if (value == null) return [];
    if (value is List<String>) return value;
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  /// From SQLite row
  factory AnalyticsSummaryModel.fromDbRow(Map<String, dynamic> row) {
    // Parse summary JSON
    final summaryJsonStr = row['summary_json'] as String;
    final summaryJson = jsonDecode(summaryJsonStr) as Map<String, dynamic>;

    return AnalyticsSummaryModel(
      summaryId: row['summary_id'] as String,
      interestProfileId: row['interest_profile_id'] as String,
      timeFilter: TimeFilter.fromString(row['time_filter'] as String),
      overview: summaryJson['overview'] as String? ?? '',
      keyPatterns:
          (summaryJson['key_patterns'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      concerningMoments: summaryJson['concerning_moments'] as String? ?? '',
      positiveMoments: summaryJson['positive_moments'] as String? ?? '',
      emotionalArc: summaryJson['emotional_arc'] as String? ?? '',
      gentleReflection: summaryJson['gentle_reflection'] as String? ?? '',
      messageCount: row['message_count'] as int,
      generatedAt: DateTime.parse(row['generated_at'] as String),
      isStale: (row['is_stale'] as String) == 'true',
    );
  }

  /// To SQLite row
  Map<String, dynamic> toDbRow() {
    final summaryJson = {
      'overview': overview,
      'key_patterns': keyPatterns,
      'concerning_moments': concerningMoments,
      'positive_moments': positiveMoments,
      'emotional_arc': emotionalArc,
      'gentle_reflection': gentleReflection,
    };

    return {
      'summary_id': summaryId,
      'interest_profile_id': interestProfileId,
      'time_filter': timeFilter.name,
      'summary_json': jsonEncode(summaryJson),
      'message_count': messageCount,
      'generated_at': generatedAt.toIso8601String(),
      'is_stale': isStale ? 'true' : 'false',
    };
  }

  AnalyticsSummaryEntity toEntity() => this;

  AnalyticsSummaryModel copyWith({
    String? summaryId,
    String? interestProfileId,
    TimeFilter? timeFilter,
    String? overview,
    List<String>? keyPatterns,
    String? concerningMoments,
    String? positiveMoments,
    String? emotionalArc,
    String? gentleReflection,
    int? messageCount,
    DateTime? generatedAt,
    bool? isStale,
  }) {
    return AnalyticsSummaryModel(
      summaryId: summaryId ?? this.summaryId,
      interestProfileId: interestProfileId ?? this.interestProfileId,
      timeFilter: timeFilter ?? this.timeFilter,
      overview: overview ?? this.overview,
      keyPatterns: keyPatterns ?? this.keyPatterns,
      concerningMoments: concerningMoments ?? this.concerningMoments,
      positiveMoments: positiveMoments ?? this.positiveMoments,
      emotionalArc: emotionalArc ?? this.emotionalArc,
      gentleReflection: gentleReflection ?? this.gentleReflection,
      messageCount: messageCount ?? this.messageCount,
      generatedAt: generatedAt ?? this.generatedAt,
      isStale: isStale ?? this.isStale,
    );
  }
}
