// metric_bar.dart

import 'package:flutter/material.dart';

import '../utils/analytics_colors.dart';

class MetricBar extends StatelessWidget {
  final String label;
  final double value; // Can be -1 to 1 (overall score) OR 0 to 1 (raw metric)
  final Color color;
  final bool isRawMetric; // true = 0-1 range, false = -1 to 1 range

  const MetricBar({
    Key? key,
    required this.label,
    required this.value,
    required this.color,
    this.isRawMetric = false, // default to overall score
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Convert to percentage based on type
    final percentage = isRawMetric
        ? AnalyticsColors.rawMetricToPercentage(value) // 0-1 stays as is
        : AnalyticsColors.scoreToPercentage(value); // -1 to 1 converts to 0-1

    // Format value for display
    final displayValue = isRawMetric
        ? AnalyticsColors.formatPercentage(value) // Show as percentage
        : AnalyticsColors.formatScore(value); // Show as score

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AnalyticsColors.textPrimary,
                  ),
                ),
              ),
              Text(
                displayValue,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              // Background bar
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AnalyticsColors.chartGrid,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Filled bar
              FractionallySizedBox(
                widthFactor: percentage,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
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
  }
}
