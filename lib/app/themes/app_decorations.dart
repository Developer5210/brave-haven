import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppDecorations {
  // Card Shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get cardShadowHover => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get floatingButtonShadow => [
    BoxShadow(
      color: AppColors.primary.withOpacity(0.3),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  // Border Radius
  static BorderRadius get radiusSmall => BorderRadius.circular(8);

  static BorderRadius get radiusMedium => BorderRadius.circular(12);

  static BorderRadius get radiusLarge => BorderRadius.circular(16);

  static BorderRadius get radiusXLarge => BorderRadius.circular(20);

  static BorderRadius get radiusFull => BorderRadius.circular(1000);

  // Standard Card Decoration
  static BoxDecoration get card => BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: radiusLarge,
    boxShadow: cardShadow,
  );

  // Colored Card Decorations
  static BoxDecoration coloredCard({
    required Color backgroundColor,
    required Color borderColor,
  }) => BoxDecoration(
    color: backgroundColor,
    borderRadius: radiusLarge,
    border: Border.all(color: borderColor, width: 1.5),
    boxShadow: cardShadow,
  );

  // Input Field Decoration
  static InputDecoration inputDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Color fillColor = AppColors.white,
    BorderRadius? borderRadius,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: fillColor,
    border: OutlineInputBorder(
      borderRadius: borderRadius ?? radiusFull,
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: borderRadius ?? radiusFull,
      borderSide: BorderSide(color: AppColors.borderLight),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: borderRadius ?? radiusFull,
      borderSide: BorderSide(color: AppColors.primary, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  );

  // Icon Container Decoration
  static BoxDecoration iconContainer({required Color backgroundColor}) =>
      BoxDecoration(color: backgroundColor, shape: BoxShape.circle);

  // Chip Decoration
  static BoxDecoration chipDecoration({
    required Color backgroundColor,
    required Color borderColor,
  }) => BoxDecoration(
    color: backgroundColor,
    borderRadius: radiusFull,
    border: Border.all(color: borderColor, width: 1.5),
  );
}
