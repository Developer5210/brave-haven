// lib/shared/widgets/feedback/app_empty_state.dart

import 'package:flutter/material.dart';

import '../../../app/themes/app_colors.dart';
import '../../../app/themes/app_spacings.dart';
import '../../../app/themes/app_text_styles.dart';

/// Empty state widget for lists/screens with no data
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final Widget? infoBox;

  const AppEmptyState({
    Key? key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.infoBox,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacings.xxxl),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacings.xxl),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacings.xxl),
            Text(
              title,
              style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacings.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (infoBox != null) ...[
              const SizedBox(height: AppSpacings.xxxl),
              infoBox!,
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacings.xxl),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Info box widget for displaying helpful information
class AppInfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color? backgroundColor;
  final Color? iconColor;

  const AppInfoBox({
    Key? key,
    required this.icon,
    required this.title,
    required this.message,
    this.backgroundColor,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacings.lg),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.infoLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: AppSpacings.iconMedium,
            color: iconColor ?? AppColors.info,
          ),
          const SizedBox(width: AppSpacings.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelBold.copyWith(
                    color: iconColor ?? AppColors.info,
                  ),
                ),
                const SizedBox(height: AppSpacings.xs),
                Text(
                  message,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: iconColor ?? AppColors.info,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
