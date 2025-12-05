import 'package:flutter/material.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../domain/entities/gpt_analysis_entity.dart';

class AiResponseCard extends StatelessWidget {
  final GptAnalysisEntity analysis;
  final ConcernLevel concernLevel;

  const AiResponseCard({
    Key? key,
    required this.analysis,
    required this.concernLevel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacings.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with AI icon and concern badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.6),
                      AppColors.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacings.sm),
              Expanded(
                child: Text(
                  'Brave Haven',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                ),
              ),
              _buildConcernBadge(),
            ],
          ),

          const SizedBox(height: AppSpacings.lg),

          // Immediate response
          if (analysis.immediateResponse.isNotEmpty) ...[
            Text(
              analysis.immediateResponse,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppSpacings.lg),
          ],

          // Emotional insight section
          if (analysis.emotionalInsight.isNotEmpty) ...[
            Text(
              'What I\'m Sensing',
              style: AppTextStyles.label.copyWith(
                color: Colors.pink,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: AppSpacings.sm),
            Text(
              analysis.emotionalInsight,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacings.md),
          ],

          // Green flags (positive flags)
          if (analysis.flagsDetected.green.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacings.sm,
              runSpacing: AppSpacings.sm,
              children: analysis.flagsDetected.green
                  .map(
                    (flag) => _buildFlagChip(
                      flag,
                      AppColors.successLight,
                      AppColors.success,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacings.md),
          ],

          // Red flags (if any)
          if (analysis.flagsDetected.red.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacings.sm,
              runSpacing: AppSpacings.sm,
              children: analysis.flagsDetected.red
                  .map(
                    (flag) => _buildFlagChip(
                      flag,
                      AppColors.errorLight,
                      AppColors.error,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacings.lg),
          ],

          // Pattern observation (if needed)
          if (analysis.patternObservation.isNotEmpty) ...[
            const SizedBox(height: AppSpacings.md),
            _buildSection(
              icon: Icons.sync_rounded,
              iconColor: Colors.orange,
              title: 'Pattern I Notice',
              content: analysis.patternObservation,
            ),
            const SizedBox(height: AppSpacings.md),
          ],

          // Gentle guidance
          if (analysis.gentleGuidance.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacings.md),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    size: 18,
                    Icons.lightbulb_outline_rounded,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: AppSpacings.sm),
                  Expanded(
                    child: Text(
                      analysis.gentleGuidance,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontStyle: FontStyle.italic,
                        color: AppColors.info,
                        height: 1.6,
                      ),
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

  Widget _buildSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: AppSpacings.xs),
            Text(
              title,
              style: AppTextStyles.label.copyWith(
                color: iconColor,
                fontSize: 15,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacings.sm),
        Text(
          content,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFlagChip(String flag, Color light, Color dark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: light.withValues(alpha: 0.50),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark.withValues(alpha: 0.75), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 14,
            color: dark.withValues(alpha: 0.90),
          ),
          const SizedBox(width: 6),
          Text(
            flag,
            style: AppTextStyles.caption.copyWith(
              color: dark.withValues(alpha: 0.90),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConcernBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getConcernColor(),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        concernLevel.toDisplayString(),
        style: AppTextStyles.caption.copyWith(
          color: _getConcernTextColor(),
          fontSize: 12,
        ),
      ),
    );
  }

  Color _getConcernColor() {
    switch (concernLevel) {
      case ConcernLevel.low:
        return AppColors.successLight;
      case ConcernLevel.medium:
        return AppColors.warningLight;
      case ConcernLevel.high:
        return AppColors.errorLight;
    }
  }

  Color _getConcernTextColor() {
    switch (concernLevel) {
      case ConcernLevel.low:
        return AppColors.success;
      case ConcernLevel.medium:
        return AppColors.warning;
      case ConcernLevel.high:
        return AppColors.error;
    }
  }

  IconData _getConcernIcon() {
    switch (concernLevel) {
      case ConcernLevel.low:
        return Icons.check_circle_rounded;
      case ConcernLevel.medium:
        return Icons.warning_rounded;
      case ConcernLevel.high:
        return Icons.error_rounded;
    }
  }
}
