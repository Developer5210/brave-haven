import 'package:flutter/material.dart';
import '../../app/themes/app_colors.dart';
import '../../app/themes/app_text_styles.dart';
import 'app_buttons.dart';

class AppLocationDisclosureDialog extends StatelessWidget {
  const AppLocationDisclosureDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.location_on_rounded,
          color: AppColors.primary,
          size: 40,
        ),
      ),
      title: Text(
        'Location Permission Required',
        style: AppTextStyles.h2.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Brave Haven includes an optional Safety Context Logging feature that allows users to attach time and location context to personal documentation entries. Background location access is required so location can be recorded during ongoing situations even when the app is not actively open, which may be unsafe or impractical.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.security_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Location data is not used for tracking, advertising, or sharing, and users can disable this feature at any time.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: 20,
        top: 8,
      ),
      actions: [
        Column(
          children: [
            AppButtons.custom(
              height: 45,

              isOutlined: true,
              text: 'No Thanks',
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: 12),
            AppButtons.custom(
              height: 45,
              text: 'Agree & Continue',
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ],
    );
  }
}
