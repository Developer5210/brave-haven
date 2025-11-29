import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';

class AnalysisHelpers {
  static const double _kNeutralThreshold = 0.10;
  static const Color _kNeutralBlue = MyAppColors.blue;
  static const Color _kPositiveGreen = MyAppColors.green;
  static const Color _kNegativeRed = MyAppColors.red;

  static const List<String> _positiveKeywords = [
    'positive',
    'joy',
    'love',
    'optimism',
    'trust',
    'anticipation',
  ];

  static const List<String> _negativeKeywords = [
    'negative',
    'anger',
    'sadness',
    'fear',
    'disgust',
    'pessimism',
    'toxic',
    'obscene',
    'threat',
    'insult',
    'identity_hate',
  ];

  static double getAbsoluteValue(double value) {
    return value.abs().clamp(0.0, 1.0);
  }

  static Color getSignedColor(double value) {
    if (value.abs() <= _kNeutralThreshold) return _kNeutralBlue;
    return value >= 0 ? _kPositiveGreen : _kNegativeRed;
  }

  static String getFlagWord(double value) {
    if (value.abs() <= _kNeutralThreshold) return 'Neutral';
    return value >= 0 ? 'Positive' : 'Negative';
  }

  static Color getAttributeColor(String attributeName, double value) {
    if (value.abs() <= _kNeutralThreshold) return _kNeutralBlue;

    final lower = attributeName.toLowerCase();
    if (_positiveKeywords.any((k) => lower.contains(k))) return _kPositiveGreen;
    if (_negativeKeywords.any((k) => lower.contains(k))) return _kNegativeRed;
    return _kNeutralBlue;
  }

  static double getDisplayPercentage(double value) {
    if (value.abs() <= _kNeutralThreshold) {
      return (1.0 - getAbsoluteValue(value)).clamp(0.0, 1.0);
    }
    return getAbsoluteValue(value);
  }
}
