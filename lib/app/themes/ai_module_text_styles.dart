import 'package:flutter/material.dart';

import 'ai_module_colors.dart';

class AiModuleTextStyles {
  // Headers
  static const h1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AiModuleColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const h2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AiModuleColors.textPrimary,
    letterSpacing: -0.3,
  );

  static const h3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AiModuleColors.textPrimary,
  );

  static const h4 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AiModuleColors.textPrimary,
  );

  // Body Text
  static const bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AiModuleColors.textPrimary,
    height: 1.6,
  );

  static const bodyMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.normal,
    color: AiModuleColors.textPrimary,
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AiModuleColors.textSecondary,
    height: 1.5,
  );

  // Caption
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AiModuleColors.textSecondary,
  );

  static const captionBold = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AiModuleColors.textSecondary,
  );

  // Labels
  static const label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AiModuleColors.textSecondary,
  );

  static const labelBold = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AiModuleColors.textPrimary,
  );

  // Subtitle
  static const subtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AiModuleColors.textSecondary,
    letterSpacing: 0.1,
  );

  // Button Text
  static const button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static const buttonSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  // Timestamp
  static const timestamp = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.normal,
    color: AiModuleColors.textTertiary,
  );

  // Italic
  static const italic = TextStyle(
    fontSize: 15,
    fontStyle: FontStyle.italic,
    color: AiModuleColors.textSecondary,
    height: 1.5,
  );
}
