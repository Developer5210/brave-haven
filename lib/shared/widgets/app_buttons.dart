import 'package:flutter/material.dart';

import '../../app/themes/app_colors.dart';
import '../../app/themes/app_spacings.dart';
import '../../app/themes/app_text_styles.dart';

abstract class AppButtons {
  static Widget icon({
    required IconData icon,
    required VoidCallback onPressed,
    Color iconColor = AppColors.white,
    Color? backgroundColor,
    Gradient? gradient,
    bool isCircle = true,
    bool isLoading = false,
    double size = 20,
  }) {
    return Container(
      width: isCircle ? null : size * 2,
      height: isCircle ? null : size * 2,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        borderRadius: isCircle ? null : BorderRadius.circular(8.0),
        gradient: (isLoading || backgroundColor != null)
            ? null
            : gradient ?? AppColors.primaryGradient,
        color: isLoading ? AppColors.borderLight : backgroundColor,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: IconButton(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textTertiary,
                ),
              )
            : Icon(icon, size: size),
        color: iconColor,
        iconSize: AppSpacings.iconMedium,
      ),
    );
  }

  static Widget custom({
    double height = 60,
    required String text,
    required VoidCallback onPressed,
    double fontSize = 16,
    EdgeInsets? padding,
    bool isOutlined = false,
    bool transparentBackground = false,
  }) {
    final bgColor = transparentBackground
        ? Colors.transparent
        : isOutlined
        ? AppColors.primary.withValues(alpha: 0.15)
        : AppColors.primary;
    final txtColor = isOutlined ? AppColors.primary : Colors.white;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: txtColor,
          elevation: 0,
          padding: padding == EdgeInsets.zero
              ? null
              : EdgeInsets.symmetric(horizontal: 48, vertical: 12),
          side: isOutlined
              ? BorderSide(color: AppColors.primary, width: 1.5)
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(isOutlined ? 24 : 28),
          ),
        ),
        child: Text(
          text,
          style: AppTextStyles.button.copyWith(
            fontSize: fontSize,
            color: txtColor,
          ),
        ),
      ),
    );
  }
}
