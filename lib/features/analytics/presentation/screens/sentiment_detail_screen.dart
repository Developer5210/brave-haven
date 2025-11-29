// sentiment_detail_screen.dart

import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_bar.dart';
import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';
import '../widgets/metric_bar.dart';
import '../widgets/radar_chart_widget.dart';

class SentimentDetailScreen extends StatelessWidget {
  final SentimentData data;

  const SentimentDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Sentiment Analysis'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Radar Chart (uses raw 0-1 values)
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: RadarChartWidget(
                title: 'Sentiment Distribution',
                dataPoints: [
                  RadarDataPoint(
                    label: 'Positive',
                    value: data.positive,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Neutral',
                    value: data.neutral,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Negative',
                    value: data.negative,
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
                  MetricBar(
                    label: 'Positive',
                    value: data.positive,
                    color: AnalyticsColors.sentimentPositive,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Neutral',
                    value: data.neutral,
                    color: AnalyticsColors.sentimentNeutral,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Negative',
                    value: data.negative,
                    color: AnalyticsColors.sentimentNegative,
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

  Widget _buildInsightsCard() {
    final dominantSentiment = _getDominantSentiment();
    final dominantValue = _getDominantValue();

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
              'The dominant sentiment in your messages is $dominantSentiment '
              '(${AnalyticsColors.formatPercentage(dominantValue)}).',
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getRecommendation(),
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            _buildSentimentBreakdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildSentimentBreakdown() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AnalyticsColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Distribution:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AnalyticsColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: (data.positive * 100).round(),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AnalyticsColors.sentimentPositive,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      bottomLeft: Radius.circular(4),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: (data.neutral * 100).round(),
                child: Container(
                  height: 8,
                  color: AnalyticsColors.sentimentNeutral,
                ),
              ),
              Expanded(
                flex: (data.negative * 100).round(),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AnalyticsColors.sentimentNegative,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(4),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              _buildLegendItem(
                'Positive',
                data.positive,
                AnalyticsColors.sentimentPositive,
              ),
              SizedBox(width: 8.0),
              _buildLegendItem(
                'Neutral',
                data.neutral,
                AnalyticsColors.sentimentNeutral,
              ),
              SizedBox(width: 8.0),
              _buildLegendItem(
                'Negative',
                data.negative,
                AnalyticsColors.sentimentNegative,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, double value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$label: ${AnalyticsColors.formatPercentage(value)}',
          style: const TextStyle(
            fontSize: 11,
            color: AnalyticsColors.textSecondary,
          ),
        ),
      ],
    );
  }

  String _getDominantSentiment() {
    if (data.positive > data.negative && data.positive > data.neutral) {
      return 'positive';
    } else if (data.negative > data.positive && data.negative > data.neutral) {
      return 'negative';
    } else {
      return 'neutral';
    }
  }

  double _getDominantValue() {
    if (data.positive > data.negative && data.positive > data.neutral) {
      return data.positive;
    } else if (data.negative > data.positive && data.negative > data.neutral) {
      return data.negative;
    } else {
      return data.neutral;
    }
  }

  String _getRecommendation() {
    final positiveRatio =
        data.positive / (data.positive + data.negative + data.neutral);
    final negativeRatio =
        data.negative / (data.positive + data.negative + data.neutral);

    if (positiveRatio > 0.6) {
      return 'Excellent! Your messages maintain a very positive tone. Keep up the good work!';
    } else if (positiveRatio > 0.4) {
      return 'Good balance of sentiment. Your messages show healthy emotional expression.';
    } else if (negativeRatio > 0.5) {
      return 'Your messages show elevated negative sentiment. Consider focusing on positive aspects when expressing yourself.';
    } else {
      return 'Your sentiment is fairly neutral. This can be appropriate depending on context.';
    }
  }
}
