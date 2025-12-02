// lib/features/ai_module/data/models/gpt_analysis_model.dart

import 'dart:convert';

import '../../domain/entities/gpt_analysis_entity.dart';

class GptAnalysisModel extends GptAnalysisEntity {
  const GptAnalysisModel({
    required super.immediateResponse,
    required super.emotionalInsight,
    required super.patternObservation,
    required super.flagsDetected,
    required super.concernLevel,
    required super.gentleGuidance,
  });

  /// From Firebase Function JSON response
  factory GptAnalysisModel.fromJson(Map<String, dynamic> json) {
    // ✅ Safely extract flags_mentioned
    final flagsData = json['flags_mentioned'];
    final flags = flagsData is Map<String, dynamic>
        ? flagsData
        : (flagsData is Map
              ? Map<String, dynamic>.from(flagsData)
              : <String, dynamic>{});

    return GptAnalysisModel(
      immediateResponse: json['immediate_response'] as String? ?? '',
      emotionalInsight: json['emotional_insight'] as String? ?? '',
      patternObservation: json['pattern_observation'] as String? ?? '',
      flagsDetected: FlagsDetectedModel.fromJson(flags),
      concernLevel: ConcernLevel.fromString(
        json['concern_level'] as String? ?? 'low',
      ),
      gentleGuidance: json['gentle_guidance'] as String? ?? '',
    );
  }

  /// From SQLite stored JSON string
  factory GptAnalysisModel.fromDbJson(String jsonString) {
    if (jsonString.isEmpty || jsonString == '{}') {
      return GptAnalysisModel.empty();
    }
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return GptAnalysisModel.fromJson(json);
    } catch (e) {
      return GptAnalysisModel.empty();
    }
  }

  /// Empty model for failed/pending messages
  factory GptAnalysisModel.empty() {
    return const GptAnalysisModel(
      immediateResponse: '',
      emotionalInsight: '',
      patternObservation: '',
      flagsDetected: FlagsDetectedModel(red: [], green: []),
      concernLevel: ConcernLevel.low,
      gentleGuidance: '',
    );
  }

  /// To JSON for Firebase/SQLite storage
  Map<String, dynamic> toJson() {
    return {
      'immediate_response': immediateResponse,
      'emotional_insight': emotionalInsight,
      'pattern_observation': patternObservation,
      'flags_mentioned': (flagsDetected as FlagsDetectedModel).toJson(),
      'concern_level': concernLevel.name,
      'gentle_guidance': gentleGuidance,
    };
  }

  /// To JSON string for SQLite
  String toDbJson() {
    return jsonEncode(toJson());
  }

  GptAnalysisEntity toEntity() => this;
}

class FlagsDetectedModel extends FlagsDetectedEntity {
  const FlagsDetectedModel({required super.red, required super.green});

  factory FlagsDetectedModel.fromJson(Map<String, dynamic> json) {
    return FlagsDetectedModel(
      red:
          (json['red'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
      green:
          (json['green'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'red': red, 'green': green};
  }
}
