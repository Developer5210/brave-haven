import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class AnalyticsFlagsCard extends StatelessWidget {
  final String concerningMoments;
  final String positiveMoments;

  const AnalyticsFlagsCard({
    Key? key,
    required this.concerningMoments,
    required this.positiveMoments,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasConcerning = concerningMoments.isNotEmpty;
    final hasPositive = positiveMoments.isNotEmpty;

    if (!hasConcerning && !hasPositive) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Positive moments
        if (hasPositive)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AiModuleColors.positiveMomentsCardBg,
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
                        color: AiModuleColors.positiveMomentsIconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Positive Moments',
                        style: AiModuleTextStyles.h3.copyWith(
                          color: AiModuleColors.cardText,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  positiveMoments,
                  style: AiModuleTextStyles.bodyMedium.copyWith(
                    color: AiModuleColors.cardText,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

        if (hasConcerning && hasPositive)
          const SizedBox(height: AiModuleSpacings.lg),

        // Concerning moments
        if (hasConcerning)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AiModuleColors.errorLight,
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
                        color: AiModuleColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.flag_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Concerning Moments',
                        style: AiModuleTextStyles.h3.copyWith(
                          color: AiModuleColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  concerningMoments,
                  style: AiModuleTextStyles.bodyMedium.copyWith(
                    color: AiModuleColors.error,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
