// lib/shared/widgets/common/app_badge.dart

import 'package:flutter/material.dart';

import '../../../app/themes/app_colors.dart';
import '../../../app/themes/app_spacings.dart';
import '../../../app/themes/app_text_styles.dart';

enum BadgeType { evidence, sos, warning, success, info }

class AppBadge extends StatelessWidget {
  final String text;
  final BadgeType type;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const AppBadge({
    Key? key,
    required this.text,
    this.type = BadgeType.info,
    this.icon,
    this.backgroundColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.sm + 2,
        vertical: AppSpacings.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: textColor ?? colors.text),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: textColor ?? colors.text,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeColors _getColors() {
    switch (type) {
      case BadgeType.evidence:
        return _BadgeColors(
          background: AppColors.successLight,
          text: AppColors.success,
        );
      case BadgeType.sos:
        return _BadgeColors(
          background: AppColors.errorLight,
          text: AppColors.error,
        );
      case BadgeType.warning:
        return _BadgeColors(
          background: AppColors.warningLight,
          text: AppColors.warning,
        );
      case BadgeType.success:
        return _BadgeColors(
          background: AppColors.successLight,
          text: AppColors.success,
        );
      case BadgeType.info:
        return _BadgeColors(
          background: AppColors.infoLight,
          text: AppColors.info,
        );
    }
  }
}

class _BadgeColors {
  final Color background;
  final Color text;

  _BadgeColors({required this.background, required this.text});
}
