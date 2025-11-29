// analytics_colors.dart

import 'package:flutter/material.dart';

/// Color Constants for Analytics
///
/// VALUE RANGE DOCUMENTATION:
///
/// 1. OVERALL SCORES (from API overallAnalysis): -1.0 to 1.0
///    - finalOverall, sentimentOverall, toneOverall, emotionOverall, toxicityOverall
///    - customFlagsAnalysis
///    - Negative = bad, Positive = good, Near-zero = neutral
///
/// 2. RAW METRICS (from API rawAnalysis): 0.0 to 1.0
///    - sentiment.positive, sentiment.negative, sentiment.neutral
///    - tone.joy, tone.anger, etc.
///    - emotion.joy, emotion.anger, etc.
///    - toxicity.toxic, toxicity.severeToxic, etc.
///    - Higher = more of that attribute
///
/// 3. TREND VALUES: -2.0 to 2.0 (difference between periods)
///    - sentimentTrend, toneTrend, emotionTrend, toxicityTrend
///
/// COLOR ZONES for -1 to 1 scores:
/// - Red Zone: -1.0 to -0.1 (Negative)
/// - Neutral Zone: -0.1 to 0.1 (Neutral/Gray)
/// - Green Zone: 0.1 to 1.0 (Positive)
class AnalyticsColors {
  // Primary App Colors
  static const Color primaryPurple = Color(0xFF6A4C9C);
  static const Color primaryPurpleLight = Color(0xFF8B6DB8);
  static const Color primaryPurpleDark = Color(0xFF4A2C7C);

  // Score-based Colors
  static const Color scoreRed = Color(0xFFE53935);
  static const Color scoreYellow = Color(0xFFFFA726);
  static const Color scoreGreen = Color(0xFF66BB6A);
  static const Color scoreNeutral = Colors.blue;

  // Chart Colors
  static const Color chartLine = Color(0xFF6A4C9C);
  static const Color chartGrid = Color(0xFFE0E0E0);
  static const Color chartBackground = Colors.white;

  // Sentiment Colors
  static const Color sentimentPositive = Color(0xFF66BB6A);
  static const Color sentimentNeutral = Color(0xFFBDBDBD);
  static const Color sentimentNegative = Color(0xFFE53935);

  // Tone Colors
  static const Color toneJoy = Color(0xFFFFEB3B);
  static const Color toneSurprise = Color(0xFFFF9800);
  static const Color toneFear = Color(0xFF9C27B0);
  static const Color toneAnger = Color(0xFFF44336);
  static const Color toneSadness = Color(0xFF2196F3);
  static const Color toneDisgust = Color(0xFF4CAF50);
  static const Color toneNeutral = Color(0xFF9E9E9E);

  // Emotion Colors (unique for each emotion)
  static const Color emotionJoy = Color(0xFFFFEB3B); // Yellow
  static const Color emotionLove = Colors.pink;
  static const Color emotionOptimism = Colors.lightBlue;
  static const Color emotionTrust = Colors.teal;
  static const Color emotionSurprise = Color(0xFFFF9800); // Orange
  static const Color emotionAnticipation = Color(0xFF9C27B0); // Purple
  static const Color emotionAnger = Color(0xFFF44336); // Red
  static const Color emotionFear = Color(0xFF673AB7); // Deep Purple
  static const Color emotionSadness = Color(0xFF2196F3); // Blue
  static const Color emotionDisgust = Color(0xFF795548); // Brown
  static const Color emotionPessimism = Color(0xFF607D8B); // Blue Grey

  // Toxicity Colors (All Red shades - higher = worse)
  static const Color toxicityToxic = Color(0xFFE53935);
  static const Color toxicitySevere = Color(0xFFC62828);
  static const Color toxicityObscene = Color(0xFFB71C1C);
  static const Color toxicityThreat = Color(0xFFFF5252);
  static const Color toxicityInsult = Color(0xFFEF5350);
  static const Color toxicityIdentity = Color(0xFFD32F2F);

  // Background Colors
  static const Color cardBackground = Colors.white;
  static const Color scaffoldBackground = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);

  // Significance threshold for scores
  // Values between -0.10 and +0.10 are considered neutral
  static const double significanceThreshold = 0.10;
  static const double trendSignificanceThreshold = 0.10;

  /// Get color for OVERALL SCORES (range: -1 to 1)
  /// Use for: finalOverall, sentimentOverall, toneOverall, emotionOverall, toxicityOverall, customFlagsAnalysis
  static Color getScoreColor(double score) {
    if (score < -significanceThreshold) return scoreRed;
    if (score > significanceThreshold) return scoreGreen;
    return scoreNeutral;
  }

  /// Get color for RAW METRICS (range: 0 to 1) based on attribute type
  /// Use for: sentiment.positive, tone.joy, emotion.anger, toxicity.toxic, etc.
  static Color getRawMetricColor(String attributeName, double value) {
    // For positive attributes, higher is better (use green tones)
    const positiveAttributes = [
      'positive',
      'joy',
      'love',
      'optimism',
      'trust',
      'surprise',
      'anticipation',
      'neutral',
    ];

    // For negative attributes, higher is worse (use red tones)
    const negativeAttributes = [
      'negative',
      'anger',
      'sadness',
      'fear',
      'disgust',
      'pessimism',
      'toxic',
      'severe',
      'obscene',
      'threat',
      'insult',
      'identity',
    ];

    final lowerName = attributeName.toLowerCase();

    if (positiveAttributes.any((attr) => lowerName.contains(attr))) {
      // Higher values are good
      if (value >= 0.5) return scoreGreen;
      if (value >= 0.3) return scoreYellow;
      return scoreRed;
    } else if (negativeAttributes.any((attr) => lowerName.contains(attr))) {
      // Higher values are bad
      if (value >= 0.5) return scoreRed;
      if (value >= 0.3) return scoreYellow;
      return scoreGreen;
    }

    // Default to neutral
    return scoreNeutral;
  }

  /// Get color for specific emotion type
  static Color getEmotionColor(String emotionName) {
    switch (emotionName.toLowerCase()) {
      case 'joy':
        return emotionJoy;
      case 'love':
        return emotionLove;
      case 'optimism':
        return emotionOptimism;
      case 'trust':
        return emotionTrust;
      case 'surprise':
        return emotionSurprise;
      case 'anticipation':
        return emotionAnticipation;
      case 'anger':
        return emotionAnger;
      case 'fear':
        return emotionFear;
      case 'sadness':
        return emotionSadness;
      case 'disgust':
        return emotionDisgust;
      case 'pessimism':
        return emotionPessimism;
      default:
        return scoreNeutral;
    }
  }

  /// Convert OVERALL SCORE (-1 to 1) to percentage (0 to 1) for display
  /// Use for: Gauge widgets and progress bars showing overall scores
  static double scoreToPercentage(double score) {
    return ((score + 1) / 2).clamp(0.0, 1.0);
  }

  /// RAW METRICS (0 to 1) are already percentages, no conversion needed
  /// Use for: Progress bars showing raw metrics
  static double rawMetricToPercentage(double value) {
    return value.clamp(0.0, 1.0);
  }

  /// Get readable label for OVERALL SCORE (-1 to 1)
  static String getScoreLabel(double score) {
    if (score <= -significanceThreshold) return 'Negative';
    if (score >= significanceThreshold) return 'Positive';
    return 'Neutral';
  }

  /// Get trend icon based on trend value
  static IconData getTrendIcon(double trend) {
    if (trend > trendSignificanceThreshold) return Icons.trending_up;
    if (trend < -trendSignificanceThreshold) return Icons.trending_down;
    return Icons.trending_flat;
  }

  /// Get trend color based on trend value
  static Color getTrendColor(double trend) {
    if (trend > trendSignificanceThreshold) return scoreGreen;
    if (trend < -trendSignificanceThreshold) return scoreRed;
    return scoreNeutral;
  }

  /// Format score for display
  static String formatScore(double score) {
    return score.toStringAsFixed(2);
  }

  /// Format percentage for display
  static String formatPercentage(double percentage) {
    return '${(percentage * 100).toStringAsFixed(1)}%';
  }
}
