// lib/app/themes/app_colors.dart
// CLEAN & UNIQUE - No duplicates

import 'package:flutter/material.dart';

abstract class AppColors {
  // ============================================================
  // PRIMARY COLORS
  // ============================================================
  static const primary = Color(0xFF9B7BFF);
  static const primaryLight = Color(0xFFB99DFF);
  static const primaryDark = Color(0xFF7C5FCC);

  static const gradientStart = Color(0xFF9B7BFF);
  static const gradientEnd = Color(0xFFB99DFF);
  static LinearGradient primaryGradient = const LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ============================================================
  // BACKGROUNDS
  // ============================================================
  static const background = Color(0xFFF5EFFF);
  static const cardBackground = Colors.white;
  static const overlay = Color(0xFFF3F4F6);

  // ============================================================
  // TEXT
  // ============================================================
  static const textPrimary = Color(0xFF333333);
  static const textSecondary = Color(0xFF666666);
  static const textTertiary = Color(0xFF999999);
  static const textOnPrimary = Colors.white;
  static const textDark = Color(0xFF1A1A1A);

  // ============================================================
  // SEMANTIC (Status Colors)
  // ============================================================
  static const success = Color(0xFF10B981);
  static const successLight = Color(0xFFE8FFE8);

  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFFF9E6);

  static const error = Color(0xFFEF4444);
  static const errorLight = Color(0xFFFEE2E2);
  static const errorBorder = Color(0xFFFECACA);

  static const info = Color(0xFF3B82F6);
  static const infoLight = Color(0xFFEEF6FF);

  // ============================================================
  // BORDERS
  // ============================================================
  static const borderLight = Color(0xFFE5E7EB);
  static const borderMedium = Color(0xFFD1D5DB);

  // ============================================================
  // SPECIFIC USE CASES
  // ============================================================
  // Message bubbles
  static const messageBubbleUser = Color(0xFFEDE9FE);
  static const messageBubbleAI = Color(0xFFF3F4F6);
  static const messageBadge = Color(0xFFF5E6FF);

  // Recording indicator
  static const recordingBg = Color(0xFFFEE2E2);
  static const recordingDot = Color(0xFFDC2626);

  // Analytics cards - unique backgrounds
  static const blueCardBg = Color(0xFFEEF6FF);
  static const blueIconBg = Color(0xFF9FC5FF);
  static const yellowCardBg = Color(0xFFFFF9E6);
  static const yellowIconBg = Color(0xFFFFD666);
  static const orangeAccent = Color(0xFFFF9800);
  static const greenCardBg = Color(0xFFE8FFE8);
  static const greenIconBg = Color(0xFF4CAF50);
  static const purpleCardBg = Color(0xFFF5E6FF);
  static const purpleIconBg = Color(0xFF9B7BFF);
  static const purpleIconBgLight = Color(0xFFE8DAFF);

  // ============================================================
  // UTILITIES
  // ============================================================
  static const white = Colors.white;
  static const black = Colors.black;
  static const transparent = Colors.transparent;

  static Color whiteOpacity(double opacity) =>
      Color.fromRGBO(255, 255, 255, opacity);

  static Color blackOpacity(double opacity) => Color.fromRGBO(0, 0, 0, opacity);
}
