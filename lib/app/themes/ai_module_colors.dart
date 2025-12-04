import 'package:flutter/material.dart';

class AiModuleColors {
  // Primary Colors
  static const primary = Color(0xFF9B7BFF);
  static const primaryLight = Color(0xFFB99DFF);
  static const primaryDark = Color(0xFF7C5FCC);

  // Gradient
  static const gradientStart = Color(0xFF9B7BFF);
  static const gradientEnd = Color(0xFFB99DFF);
  static LinearGradient primaryGradient = const LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Background Colors
  static const background = Color(0xFFF5EFFF);
  static const cardBackground = Colors.white;
  static const overlayBackground = Color(0xFFF3F4F6);

  // Text Colors
  static const textPrimary = Color(0xFF333333); // Primary heading
  static const textSecondary = Color(0xFF666666);
  static const textTertiary = Color(0xFF999999);
  static const textOnPrimary = Colors.white;

  // Analytics Card Colors - EXACT FROM DESIGN
  static const journeyCardBg = Color(0xFFEEF6FF);
  static const journeyIconBg = Color(0xFF9FC5FF);
  static const journeySubCardBg = Color(0xFFFFFFFF);
  static const patternsCardBg = Color(0xFFFFF9E6);
  static const patternsIconBg = Color(0xFFFFD666);
  static const patternsPoints = Color(0xFFFF9800);
  static const positiveMomentsCardBg = Color(0xFFE8FFE8);
  static const positiveMomentsIconBg = Color(0xFF4CAF50);
  static const reflectionCardBg = Color(0xFFF5E6FF);
  static const reflectionIconBg = Color(0xFF9B7BFF);
  static const cardText = Color(0xFF333333);

  // Message Badge
  static const messageBadgeBg = Color(0xFFF5E6FF);
  static const messageBadgeText = Color(0xFF9B7BFF);

  // Semantic Colors
  static const success = Color(0xFF10B981);
  static const successLight = Color(0xFFE8FFE8);

  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFFF9E6);

  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEE2E2);
  static const errorBorder = Color(0xFFFECACA);

  static const info = Color(0xFF3B82F6);
  static const infoLight = Color(0xFFEEF6FF);

  // Border Colors
  static const borderLight = Color(0xFFE5E7EB);
  static const borderMedium = Color(0xFFD1D5DB);

  // Message Bubbles
  static const userMessageBg = Color(0xFFEDE9FE);
  static const aiMessageBg = Color(0xFFF3F4F6);

  // Recording
  static const recordingBg = Color(0xFFFEE2E2);
  static const recordingDot = Color(0xFFDC2626);

  // White with opacity
  static Color whiteOpacity(double opacity) =>
      Color.fromRGBO(255, 255, 255, opacity);
}
