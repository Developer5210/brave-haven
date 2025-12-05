import 'package:flutter/material.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';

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
              color: AppColors.greenCardBg,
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
                        color: AppColors.greenIconBg,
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
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  positiveMoments,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

        if (hasConcerning && hasPositive)
          const SizedBox(height: AppSpacings.lg),

        // Concerning moments
        if (hasConcerning)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.errorLight,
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
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.flag_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Concerning Moments',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  concerningMoments,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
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
