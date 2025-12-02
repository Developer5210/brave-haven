// lib/features/ai_module/domain/entities/gpt_analysis_entity.dart

/// Represents GPT's analysis response for a single message
class GptAnalysisEntity {
  final String immediateResponse;
  final String emotionalInsight;
  final String patternObservation;
  final FlagsDetectedEntity flagsDetected;
  final ConcernLevel concernLevel;
  final String gentleGuidance;

  const GptAnalysisEntity({
    required this.immediateResponse,
    required this.emotionalInsight,
    required this.patternObservation,
    required this.flagsDetected,
    required this.concernLevel,
    required this.gentleGuidance,
  });

  @override
  List<Object?> get props => [
    immediateResponse,
    emotionalInsight,
    patternObservation,
    flagsDetected,
    concernLevel,
    gentleGuidance,
  ];
}

/// Flags detected in the message
class FlagsDetectedEntity {
  final List<String> red;
  final List<String> green;

  const FlagsDetectedEntity({required this.red, required this.green});

  @override
  List<Object?> get props => [red, green];
}

/// Concern level enum
enum ConcernLevel {
  low,
  medium,
  high;

  static ConcernLevel fromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return ConcernLevel.low;
      case 'medium':
        return ConcernLevel.medium;
      case 'high':
        return ConcernLevel.high;
      default:
        return ConcernLevel.low;
    }
  }

  String toDisplayString() {
    switch (this) {
      case ConcernLevel.low:
        return 'Low';
      case ConcernLevel.medium:
        return 'Medium';
      case ConcernLevel.high:
        return 'High';
    }
  }
}
