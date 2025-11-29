// tone_detail_screen.dart

import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_bar.dart';
import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';
import '../widgets/metric_bar.dart';
import '../widgets/radar_chart_widget.dart';

class ToneDetailScreen extends StatelessWidget {
  final ToneData data;

  const ToneDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Tone Analysis'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Radar Chart (uses raw 0-1 values)
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: RadarChartWidget(
                title: 'Tone Distribution',
                dataPoints: [
                  RadarDataPoint(
                    label: 'Joy',
                    value: data.joy,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Surprise',
                    value: data.surprise,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Neutral',
                    value: data.neutral,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Sadness',
                    value: data.sadness,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Fear',
                    value: data.fear,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Anger',
                    value: data.anger,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Disgust',
                    value: data.disgust,
                    isRawMetric: true, // 0-1 range
                  ),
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

                  // Positive Tones
                  _buildCategoryHeader(
                    'Positive Tones',
                    AnalyticsColors.scoreGreen,
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Joy',
                    value: data.joy,
                    color: AnalyticsColors.toneJoy,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Surprise',
                    value: data.surprise,
                    color: AnalyticsColors.toneSurprise,
                    isRawMetric: true, // 0-1 range
                  ),

                  const SizedBox(height: 20),

                  // Neutral Tone
                  _buildCategoryHeader(
                    'Neutral Tone',
                    AnalyticsColors.scoreNeutral,
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Neutral',
                    value: data.neutral,
                    color: AnalyticsColors.toneNeutral,
                    isRawMetric: true, // 0-1 range
                  ),

                  const SizedBox(height: 20),

                  // Negative Tones
                  _buildCategoryHeader(
                    'Negative Tones',
                    AnalyticsColors.scoreRed,
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Sadness',
                    value: data.sadness,
                    color: AnalyticsColors.toneSadness,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Fear',
                    value: data.fear,
                    color: AnalyticsColors.toneFear,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Anger',
                    value: data.anger,
                    color: AnalyticsColors.toneAnger,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Disgust',
                    value: data.disgust,
                    color: AnalyticsColors.toneDisgust,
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

  Widget _buildInsightsCard() {
    final dominantTone = _getDominantTone();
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
              'Your dominant tone is $dominantTone (${AnalyticsColors.formatPercentage(dominantValue)}).',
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

  String _getDominantTone() {
    final tones = {
      'joy': data.joy,
      'surprise': data.surprise,
      'neutral': data.neutral,
      'sadness': data.sadness,
      'fear': data.fear,
      'anger': data.anger,
      'disgust': data.disgust,
    };

    var maxTone = tones.entries.first;
    for (var entry in tones.entries) {
      if (entry.value > maxTone.value) {
        maxTone = entry;
      }
    }

    return maxTone.key;
  }

  double _getDominantValue() {
    return [
      data.joy,
      data.surprise,
      data.neutral,
      data.sadness,
      data.fear,
      data.anger,
      data.disgust,
    ].reduce((a, b) => a > b ? a : b);
  }

  String _calculateEmotionalBalance() {
    final positive = data.joy + data.surprise;
    final negative = data.anger + data.fear + data.sadness + data.disgust;
    final neutral = data.neutral;

    final total = positive + negative + neutral;
    final positiveRatio = total > 0 ? positive / total : 0;
    final negativeRatio = total > 0 ? negative / total : 0;

    if (positiveRatio > 0.5) {
      return 'Your messages show a predominantly positive emotional tone. This suggests healthy, upbeat communication.';
    } else if (negativeRatio > 0.5) {
      return 'Your messages show elevated negative emotional indicators. Consider focusing on positive expressions to improve your communication tone.';
    } else {
      return 'Your emotional tone is balanced between positive and negative expressions, with a notable neutral component.';
    }
  }
}
