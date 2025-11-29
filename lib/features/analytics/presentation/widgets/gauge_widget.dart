// gauge_widget.dart

import 'dart:math' as math;

import 'package:app/app/themes/app_styles.dart';
import 'package:flutter/material.dart';

import '../utils/analytics_colors.dart';

class GaugeWidget extends StatelessWidget {
  final String title;
  final double value; // -1 to 1 range (overall score)
  final double size;

  const GaugeWidget({
    super.key,
    required this.title,
    required this.value,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    // Convert -1..1 to 0..1 for display
    final percentage = AnalyticsColors.scoreToPercentage(value);
    final color = AnalyticsColors.getScoreColor(value);
    final label = AnalyticsColors.getScoreLabel(value);

    return Column(
      children: [
        Text(title, style: AppStyles.body()),
        const SizedBox(height: 8),
        SizedBox(
          width: size,
          height: size * 0.6,
          child: CustomPaint(
            painter: GaugePainter(percentage: percentage, activeColor: color),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AnalyticsColors.formatPercentage(percentage),
          style: AppStyles.body2(color: color),
        ),
        const SizedBox(height: 4),
        Text(label, style: AppStyles.body3(color: color)),
        const SizedBox(height: 4),
        Text(
          'Score: ${AnalyticsColors.formatScore(value)}',
          style: AppStyles.body4(),
        ),
      ],
    );
  }
}

class GaugePainter extends CustomPainter {
  final double percentage; // 0 to 1
  final Color activeColor;
  final Color inactiveColor;
  final double strokeWidth;

  GaugePainter({
    required this.percentage,
    required this.activeColor,
    this.inactiveColor = AnalyticsColors.chartGrid,
    this.strokeWidth = 10,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - strokeWidth / 2;

    // Draw background arc
    final backgroundPaint = Paint()
      ..color = inactiveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi, // Start from left (180 degrees)
      math.pi, // Draw 180 degrees
      false,
      backgroundPaint,
    );

    // Draw active arc
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      math.pi * percentage, // Fill based on percentage
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(GaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.activeColor != activeColor;
  }
}
