// aspect_card.dart

import 'package:flutter/material.dart';

import '../utils/analytics_colors.dart';

class AspectCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final double score; // -1 to 1 (overall score)
  final double trend; // Difference between periods (can be -2 to 2)
  final VoidCallback onTap;

  const AspectCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.score,
    required this.trend,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ Get color based on SCORE value (-1 to 1)
    final scoreColor = AnalyticsColors.getScoreColor(score);
    final scoreLabel = AnalyticsColors.getScoreLabel(score);

    // ✅ Get trend icon and color
    final trendIcon = AnalyticsColors.getTrendIcon(trend);
    final trendColor = AnalyticsColors.getTrendColor(trend);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AnalyticsColors.primaryPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AnalyticsColors.primaryPurple,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),

              // Title and Score
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AnalyticsColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // ✅ Label badge with matching color
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scoreColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: scoreColor.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            scoreLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: scoreColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // ✅ Score value with matching color
                        Text(
                          AnalyticsColors.formatScore(score),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: scoreColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Trend indicator
              Column(
                children: [
                  Icon(trendIcon, color: trendColor, size: 28),
                  const SizedBox(height: 2),
                  Text(
                    trend > 0
                        ? '+${AnalyticsColors.formatScore(trend)}'
                        : AnalyticsColors.formatScore(trend),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: trendColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 8),

              // Arrow
              const Icon(Icons.chevron_right, color: AnalyticsColors.textHint),
            ],
          ),
        ),
      ),
    );
  }
}
