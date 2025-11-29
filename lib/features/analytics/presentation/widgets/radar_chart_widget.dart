// radar_chart_widget.dart

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/analytics_colors.dart';

class RadarChartWidget extends StatelessWidget {
  final String title;
  final List<RadarDataPoint> dataPoints;
  final double size;

  const RadarChartWidget({
    Key? key,
    required this.title,
    required this.dataPoints,
    this.size = 250,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AnalyticsColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: RadarChartPainter(dataPoints: dataPoints),
          ),
        ),
      ],
    );
  }
}

class RadarDataPoint {
  final String label;
  final double value; // Can be -1 to 1 (overall score) OR 0 to 1 (raw metric)
  final Color? color;
  final bool isRawMetric; // true = 0-1 range, false = -1 to 1 range

  RadarDataPoint({
    required this.label,
    required this.value,
    this.color,
    this.isRawMetric = false, // default to overall score
  });
}

class RadarChartPainter extends CustomPainter {
  final List<RadarDataPoint> dataPoints;
  final Color fillColor;
  final Color strokeColor;
  final Color gridColor;
  final Color labelColor;

  RadarChartPainter({
    required this.dataPoints,
    this.fillColor = const Color(0x806A4C9C),
    this.strokeColor = AnalyticsColors.primaryPurple,
    this.gridColor = AnalyticsColors.chartGrid,
    this.labelColor = AnalyticsColors.textSecondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 60;
    final angleStep = (2 * math.pi) / dataPoints.length;

    // Draw grid circles
    _drawGrid(canvas, center, radius);

    // Draw axis lines and labels
    _drawAxes(canvas, center, radius, angleStep);

    // Draw data polygon
    _drawDataPolygon(canvas, center, radius, angleStep);
  }

  void _drawGrid(Canvas canvas, Offset center, double radius) {
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw 5 concentric circles (representing 0, 0.25, 0.5, 0.75, 1.0)
    for (int i = 1; i <= 5; i++) {
      final r = radius * (i / 5);
      canvas.drawCircle(center, r, gridPaint);
    }
  }

  void _drawAxes(
    Canvas canvas,
    Offset center,
    double radius,
    double angleStep,
  ) {
    final axisPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < dataPoints.length; i++) {
      final angle = -math.pi / 2 + i * angleStep; // Start from top
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);

      // Draw axis line
      canvas.drawLine(center, Offset(x, y), axisPaint);

      // Draw label
      final labelX = center.dx + (radius + 40) * math.cos(angle);
      final labelY = center.dy + (radius + 40) * math.sin(angle);

      final textPainter = TextPainter(
        text: TextSpan(
          text: dataPoints[i].label,
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(labelX - textPainter.width / 2, labelY - textPainter.height / 2),
      );
    }
  }

  void _drawDataPolygon(
    Canvas canvas,
    Offset center,
    double radius,
    double angleStep,
  ) {
    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < dataPoints.length; i++) {
      final angle = -math.pi / 2 + i * angleStep;
      final dataPoint = dataPoints[i];

      // Normalize value to 0-1 range based on type
      final normalizedValue = dataPoint.isRawMetric
          ? dataPoint.value.clamp(0.0, 1.0) // Already 0-1, just clamp
          : ((dataPoint.value + 1) / 2).clamp(
              0.0,
              1.0,
            ); // Convert -1..1 to 0..1

      final distance = radius * normalizedValue;
      final x = center.dx + distance * math.cos(angle);
      final y = center.dy + distance * math.sin(angle);
      points.add(Offset(x, y));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Fill polygon
    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Stroke polygon
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, strokePaint);

    // Draw data points
    final dotPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(RadarChartPainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints;
  }
}
