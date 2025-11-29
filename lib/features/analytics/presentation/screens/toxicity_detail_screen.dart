// toxicity_detail_screen.dart

import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_bar.dart';
import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';
import '../widgets/metric_bar.dart';
import '../widgets/radar_chart_widget.dart';

class ToxicityDetailScreen extends StatelessWidget {
  final ToxicityData data;

  const ToxicityDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Toxicity Analysis'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Radar Chart (uses raw 0-1 values)
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.white,
              child: RadarChartWidget(
                title: 'Toxicity Distribution',
                dataPoints: [
                  RadarDataPoint(
                    label: 'Toxic',
                    value: data.toxic,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Severe Toxic',
                    value: data.severeToxic,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Obscene',
                    value: data.obscene,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Threat',
                    value: data.threat,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Insult',
                    value: data.insult,
                    isRawMetric: true, // 0-1 range
                  ),
                  RadarDataPoint(
                    label: 'Identity Hate',
                    value: data.identityHate,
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
                    label: 'Toxic',
                    value: data.toxic,
                    color: AnalyticsColors.toxicityToxic,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Severe Toxic',
                    value: data.severeToxic,
                    color: AnalyticsColors.toxicitySevere,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Obscene',
                    value: data.obscene,
                    color: AnalyticsColors.toxicityObscene,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Threat',
                    value: data.threat,
                    color: AnalyticsColors.toxicityThreat,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Insult',
                    value: data.insult,
                    color: AnalyticsColors.toxicityInsult,
                    isRawMetric: true, // 0-1 range
                  ),
                  const SizedBox(height: 12),
                  MetricBar(
                    label: 'Identity Hate',
                    value: data.identityHate,
                    color: AnalyticsColors.toxicityIdentity,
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
    // Calculate average toxicity (raw 0-1 values, higher = more toxic)
    final avgToxicity =
        (data.toxic +
            data.severeToxic +
            data.obscene +
            data.threat +
            data.insult +
            data.identityHate) /
        6;

    final assessment = _getAssessment(avgToxicity);
    final highestCategory = _getHighestCategory();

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
              'Average toxicity level: ${AnalyticsColors.formatPercentage(avgToxicity)}',
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              assessment,
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textSecondary,
                height: 1.5,
              ),
            ),
            if (highestCategory != null) ...[
              const SizedBox(height: 8),
              Text(
                'Highest indicator: ${highestCategory['name']} (${AnalyticsColors.formatPercentage(highestCategory['value'])})',
                style: const TextStyle(
                  fontSize: 14,
                  color: AnalyticsColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            if (avgToxicity > 0.1) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AnalyticsColors.scoreYellow.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AnalyticsColors.scoreYellow.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AnalyticsColors.scoreYellow,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Consider reviewing your communication style for more positive, respectful interaction.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AnalyticsColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getAssessment(double avgToxicity) {
    // Raw toxicity values: 0 = no toxicity (good), 1 = high toxicity (bad)
    if (avgToxicity < 0.05) {
      return 'Excellent! Your messages show very low toxicity levels. Keep up the positive, respectful communication!';
    } else if (avgToxicity < 0.15) {
      return 'Good! Your messages maintain a respectful tone with minimal toxicity indicators.';
    } else if (avgToxicity < 0.3) {
      return 'Your messages show some toxicity indicators. Consider being more mindful of your language and tone.';
    } else if (avgToxicity < 0.5) {
      return 'Your messages show moderate toxicity levels. It\'s important to review your communication approach for more positive interactions.';
    } else {
      return 'Your messages show elevated toxicity levels. Please focus on respectful, constructive communication and consider the impact of your words.';
    }
  }

  Map<String, dynamic>? _getHighestCategory() {
    final categories = {
      'Toxic': data.toxic,
      'Severe Toxic': data.severeToxic,
      'Obscene': data.obscene,
      'Threat': data.threat,
      'Insult': data.insult,
      'Identity Hate': data.identityHate,
    };

    var maxCategory = categories.entries.first;
    for (var entry in categories.entries) {
      if (entry.value > maxCategory.value) {
        maxCategory = entry;
      }
    }

    // Only return if the value is significant (> 5%)
    if (maxCategory.value > 0.05) {
      return {'name': maxCategory.key, 'value': maxCategory.value};
    }

    return null;
  }
}
