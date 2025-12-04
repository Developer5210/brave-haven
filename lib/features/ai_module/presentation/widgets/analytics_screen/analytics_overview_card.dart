import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class AnalyticsOverviewCard extends StatelessWidget {
  final String overview;
  final String emotionalArc;

  const AnalyticsOverviewCard({
    Key? key,
    required this.overview,
    required this.emotionalArc,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AiModuleColors.journeyCardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AiModuleColors.journeyIconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_stories_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Your Journey',
                  style: AiModuleTextStyles.h3.copyWith(
                    color: AiModuleColors.cardText,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Overview text
          Text(
            overview,
            style: AiModuleTextStyles.bodyMedium.copyWith(
              color: AiModuleColors.cardText,
              height: 1.6,
            ),
          ),

          if (emotionalArc.isNotEmpty) ...[
            const SizedBox(height: 16),

            // Emotional Journey Sub-card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AiModuleColors.journeySubCardBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.show_chart_rounded,
                        size: 18,
                        color: AiModuleColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Emotional Journey',
                        style: AiModuleTextStyles.labelBold.copyWith(
                          color: AiModuleColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    emotionalArc,
                    style: AiModuleTextStyles.bodySmall.copyWith(
                      color: AiModuleColors.cardText,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
