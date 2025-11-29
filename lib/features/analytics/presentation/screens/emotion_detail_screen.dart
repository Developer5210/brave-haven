// emotion_detail_screen.dart

import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_bar.dart';
import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';
import '../widgets/metric_bar.dart';

class EmotionDetailScreen extends StatelessWidget {
  final EmotionData data;

  const EmotionDetailScreen({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Emotion Analysis'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Emotion Distribution Visualization
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: Column(
                children: [
                  const Text(
                    'Emotion Distribution',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AnalyticsColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildEmotionGrid(),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Detailed Metrics
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detailed Breakdown',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AnalyticsColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Positive Emotions
                  _buildCategoryHeader(
                    'Positive Emotions',
                    AnalyticsColors.scoreGreen,
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Joy',
                    value: data.joy,
                    color: AnalyticsColors.emotionJoy,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Love',
                    value: data.love,
                    color: AnalyticsColors.emotionLove,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Optimism',
                    value: data.optimism,
                    color: AnalyticsColors.emotionOptimism,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Trust',
                    value: data.trust,
                    color: AnalyticsColors.emotionTrust,
                    isRawMetric: true, // 0-1 range
                  ),

                  const SizedBox(height: 24),

                  // Neutral Emotions
                  _buildCategoryHeader(
                    'Neutral Emotions',
                    AnalyticsColors.scoreNeutral,
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Surprise',
                    value: data.surprise,
                    color: AnalyticsColors.emotionSurprise,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Anticipation',
                    value: data.anticipation,
                    color: AnalyticsColors.emotionAnticipation,
                    isRawMetric: true, // 0-1 range
                  ),

                  const SizedBox(height: 24),

                  // Negative Emotions
                  _buildCategoryHeader(
                    'Negative Emotions',
                    AnalyticsColors.scoreRed,
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Anger',
                    value: data.anger,
                    color: AnalyticsColors.emotionAnger,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Fear',
                    value: data.fear,
                    color: AnalyticsColors.emotionFear,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Sadness',
                    value: data.sadness,
                    color: AnalyticsColors.emotionSadness,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Disgust',
                    value: data.disgust,
                    color: AnalyticsColors.emotionDisgust,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 8),
                  MetricBar(
                    label: 'Pessimism',
                    value: data.pessimism,
                    color: AnalyticsColors.emotionPessimism,
                    isRawMetric: true, // 0-1 range
                  ),

                  const SizedBox(height: 24),

                  // Insights Card
                  _buildInsightsCard(),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmotionGrid() {
    final emotions = [
      _EmotionItem(
        'Joy',
        data.joy,
        Icons.sentiment_very_satisfied,
        AnalyticsColors.emotionJoy,
      ),
      _EmotionItem(
        'Love',
        data.love,
        Icons.favorite,
        AnalyticsColors.emotionLove,
      ),
      _EmotionItem(
        'Optimism',
        data.optimism,
        Icons.sunny,
        AnalyticsColors.emotionOptimism,
      ),
      _EmotionItem(
        'Trust',
        data.trust,
        Icons.handshake,
        AnalyticsColors.emotionTrust,
      ),
      _EmotionItem(
        'Surprise',
        data.surprise,
        Icons.sentiment_neutral,
        AnalyticsColors.emotionSurprise,
      ),
      _EmotionItem(
        'Anticipation',
        data.anticipation,
        Icons.query_builder,
        AnalyticsColors.emotionAnticipation,
      ),
      _EmotionItem(
        'Anger',
        data.anger,
        Icons.sentiment_very_dissatisfied,
        AnalyticsColors.emotionAnger,
      ),
      _EmotionItem(
        'Fear',
        data.fear,
        Icons.warning,
        AnalyticsColors.emotionFear,
      ),
      _EmotionItem(
        'Sadness',
        data.sadness,
        Icons.sentiment_dissatisfied,
        AnalyticsColors.emotionSadness,
      ),
      _EmotionItem(
        'Disgust',
        data.disgust,
        Icons.block,
        AnalyticsColors.emotionDisgust,
      ),
      _EmotionItem(
        'Pessimism',
        data.pessimism,
        Icons.cloud,
        AnalyticsColors.emotionPessimism,
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: emotions.map((emotion) {
        // Raw metric: value is already 0-1, use directly for percentage
        final percentage = emotion.value;

        return Container(
          width: 100,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: emotion.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: emotion.color.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(emotion.icon, color: emotion.color, size: 32),
              const SizedBox(height: 8),
              Text(
                emotion.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: emotion.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                AnalyticsColors.formatPercentage(percentage),
                style: const TextStyle(
                  fontSize: 11,
                  color: AnalyticsColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInsightsCard() {
    final dominantEmotion = _getDominantEmotion();
    final dominantValue = _getDominantValue();
    final emotionalBalance = _calculateEmotionalBalance();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AnalyticsColors.primaryPurple,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Insights',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AnalyticsColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Your dominant emotion is $dominantEmotion (${AnalyticsColors.formatPercentage(dominantValue)}).',
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              emotionalBalance,
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getDominantEmotion() {
    final emotions = {
      'joy': data.joy,
      'love': data.love,
      'optimism': data.optimism,
      'trust': data.trust,
      'surprise': data.surprise,
      'anticipation': data.anticipation,
      'anger': data.anger,
      'fear': data.fear,
      'sadness': data.sadness,
      'disgust': data.disgust,
      'pessimism': data.pessimism,
    };

    var maxEmotion = emotions.entries.first;
    for (var entry in emotions.entries) {
      if (entry.value > maxEmotion.value) {
        maxEmotion = entry;
      }
    }

    return maxEmotion.key;
  }

  double _getDominantValue() {
    return [
      data.joy,
      data.love,
      data.optimism,
      data.trust,
      data.surprise,
      data.anticipation,
      data.anger,
      data.fear,
      data.sadness,
      data.disgust,
      data.pessimism,
    ].reduce((a, b) => a > b ? a : b);
  }

  String _calculateEmotionalBalance() {
    final positive = data.joy + data.love + data.optimism + data.trust;
    final negative =
        data.anger + data.fear + data.sadness + data.disgust + data.pessimism;
    final neutral = data.surprise + data.anticipation;

    final total = positive + negative + neutral;
    final positiveRatio = total > 0 ? positive / total : 0;
    final negativeRatio = total > 0 ? negative / total : 0;

    if (positiveRatio > 0.5) {
      return 'Your emotional state leans positive, showing healthy emotional expression and well-being.';
    } else if (negativeRatio > 0.4) {
      return 'Your messages show elevated negative emotions. Consider focusing on positive aspects and seeking support if needed.';
    } else {
      return 'Your emotions are fairly balanced between positive and negative expressions, with a mix of different feelings.';
    }
  }
}

class _EmotionItem {
  final String name;
  final double value;
  final IconData icon;
  final Color color;

  _EmotionItem(this.name, this.value, this.icon, this.color);
}
