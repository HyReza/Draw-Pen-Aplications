import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/bezier_curve.dart';
import '../../domain/entities/drawing_stroke.dart';

class LaserTrailPainter extends CustomPainter {
  final List<DrawingStroke> laserStrokes;

  LaserTrailPainter({required this.laserStrokes});

  @override
  void paint(Canvas canvas, Size size) {
    final now = DateTime.now();

    for (final stroke in laserStrokes) {
      if (stroke.points.isEmpty) continue;

      final age = now.difference(stroke.createdAt);
      final progress = age.inMilliseconds / AppConstants.laserDuration.inMilliseconds;
      if (progress >= 1.0) continue;

      final alpha = (1.0 - progress).clamp(0.0, 1.0);
      final offsets = stroke.points.map((p) => p.offset).toList();
      final path = BezierCurveUtils.generateSmoothPath(offsets);

      // Outer Neon Glow
      final glowPaint = Paint()
        ..color = const Color(0xFFFF1744).withOpacity(0.7 * alpha)
        ..strokeWidth = (stroke.strokeWidth * 2.8) * (1.0 - progress * 0.3)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

      // Inner Laser Core
      final corePaint = Paint()
        ..color = Colors.white.withOpacity(alpha)
        ..strokeWidth = (stroke.strokeWidth * 0.9) * (1.0 - progress * 0.2)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, corePaint);
    }
  }

  @override
  bool shouldRepaint(covariant LaserTrailPainter oldDelegate) {
    return true;
  }
}
