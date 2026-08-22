import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/utils/bezier_curve.dart';
import '../../domain/entities/drawing_stroke.dart';
import '../../domain/entities/drawing_tool.dart';
import '../../domain/entities/shape_type.dart';
import '../../domain/entities/drawing_shape.dart';
import '../../domain/entities/text_annotation.dart';

class CanvasPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final DrawingStroke? currentStroke;
  final List<DrawingShape> shapes;
  final List<TextAnnotation> textAnnotations;
  final Offset? stylusHoverPosition;
  final double currentPressure;
  final DrawingToolType activeTool;
  final Color activeColor;

  CanvasPainter({
    required this.strokes,
    this.currentStroke,
    required this.shapes,
    required this.textAnnotations,
    this.stylusHoverPosition,
    this.currentPressure = 0.5,
    this.activeTool = DrawingToolType.pen,
    this.activeColor = Colors.blue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Paint Completed Strokes
    for (final stroke in strokes) {
      _paintStroke(canvas, stroke);
    }

    // 2. Paint Current In-Progress Stroke
    if (currentStroke != null) {
      _paintStroke(canvas, currentStroke!);
    }

    // 3. Paint Geometric Shapes
    for (final shape in shapes) {
      _paintShape(canvas, shape);
    }

    // 4. Paint Text Annotations
    for (final textAnno in textAnnotations) {
      _paintTextAnnotation(canvas, textAnno);
    }

    // 5. Paint Stylus Hover Indicator (Xiaomi Focus Pen hover pointer)
    if (stylusHoverPosition != null) {
      _paintHoverIndicator(canvas, stylusHoverPosition!);
    }
  }

  void _paintStroke(Canvas canvas, DrawingStroke stroke) {
    if (stroke.points.isEmpty) return;

    final offsets = stroke.points.map((p) => p.offset).toList();

    switch (stroke.tool) {
      case DrawingToolType.highlighter:
        final paint = Paint()
          ..color = stroke.color
          ..strokeWidth = stroke.strokeWidth
          ..strokeCap = StrokeCap.square
          ..strokeJoin = StrokeJoin.miter
          ..style = PaintingStyle.stroke
          ..blendMode = BlendMode.srcOver;

        final path = BezierCurveUtils.generateSmoothPath(offsets);
        canvas.drawPath(path, paint);
        break;

      case DrawingToolType.calligraphy:
        final paint = Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill;

        for (int i = 0; i < stroke.points.length; i++) {
          final pt = stroke.points[i];
          final radius = (stroke.strokeWidth * pt.pressure).clamp(2.0, 30.0);
          final rect = Rect.fromCenter(
            center: pt.offset,
            width: radius * 1.8,
            height: radius * 0.6,
          );
          canvas.save();
          canvas.translate(pt.offset.dx, pt.offset.dy);
          canvas.rotate(-math.pi / 4); // 45 degree chisel tip angle
          canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: radius * 1.8, height: radius * 0.6), paint);
          canvas.restore();
        }
        break;

      case DrawingToolType.neon:
        // Outer Glow
        final glowPaint = Paint()
          ..color = stroke.color.withOpacity(0.6)
          ..strokeWidth = stroke.strokeWidth * 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

        // Core Sharp Line
        final corePaint = Paint()
          ..color = Colors.white
          ..strokeWidth = stroke.strokeWidth * 0.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

        final path = BezierCurveUtils.generateSmoothPath(offsets);
        canvas.drawPath(path, glowPaint);
        canvas.drawPath(path, corePaint);
        break;

      case DrawingToolType.pencil:
        final paint = Paint()
          ..color = stroke.color.withOpacity(0.7)
          ..strokeWidth = stroke.strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

        final path = BezierCurveUtils.generateSmoothPath(offsets);
        canvas.drawPath(path, paint);
        break;

      default: // Regular Pen
        final paint = Paint()
          ..color = stroke.color
          ..strokeWidth = stroke.strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

        final path = BezierCurveUtils.generateSmoothPath(offsets);
        canvas.drawPath(path, paint);
        break;
    }
  }

  void _paintShape(Canvas canvas, DrawingShape shape) {
    final paint = Paint()
      ..color = shape.color
      ..strokeWidth = shape.strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = shape.isFilled && shape.fillColor != null
        ? (Paint()
            ..color = shape.fillColor!
            ..style = PaintingStyle.fill)
        : null;

    final start = shape.startPoint;
    final end = shape.endPoint;

    switch (shape.type) {
      case ShapeType.line:
        canvas.drawLine(start, end, paint);
        break;

      case ShapeType.arrow:
        _drawArrow(canvas, start, end, paint, isDouble: false);
        break;

      case ShapeType.doubleArrow:
        _drawArrow(canvas, start, end, paint, isDouble: true);
        break;

      case ShapeType.rectangle:
        final rect = Rect.fromPoints(start, end);
        if (fillPaint != null) canvas.drawRect(rect, fillPaint);
        canvas.drawRect(rect, paint);
        break;

      case ShapeType.roundedRectangle:
        final rrect = RRect.fromRectAndRadius(
          Rect.fromPoints(start, end),
          const Radius.circular(12),
        );
        if (fillPaint != null) canvas.drawRRect(rrect, fillPaint);
        canvas.drawRRect(rrect, paint);
        break;

      case ShapeType.circle:
        final radius = (end - start).distance / 2;
        final center = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
        if (fillPaint != null) canvas.drawCircle(center, radius, fillPaint);
        canvas.drawCircle(center, radius, paint);
        break;

      case ShapeType.ellipse:
        final rect = Rect.fromPoints(start, end);
        if (fillPaint != null) canvas.drawOval(rect, fillPaint);
        canvas.drawOval(rect, paint);
        break;

      case ShapeType.triangle:
        final path = Path()
          ..moveTo((start.dx + end.dx) / 2, start.dy)
          ..lineTo(end.dx, end.dy)
          ..lineTo(start.dx, end.dy)
          ..close();
        if (fillPaint != null) canvas.drawPath(path, fillPaint);
        canvas.drawPath(path, paint);
        break;

      case ShapeType.star:
        _drawStar(canvas, start, end, paint, fillPaint);
        break;

      case ShapeType.speechBubble:
        _drawSpeechBubble(canvas, start, end, paint, fillPaint);
        break;
    }
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, Paint paint, {required bool isDouble}) {
    canvas.drawLine(start, end, paint);

    const arrowLength = 20.0;
    const arrowAngle = math.pi / 6;

    final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);

    // End Arrow Head
    final p1 = Offset(
      end.dx - arrowLength * math.cos(angle - arrowAngle),
      end.dy - arrowLength * math.sin(angle - arrowAngle),
    );
    final p2 = Offset(
      end.dx - arrowLength * math.cos(angle + arrowAngle),
      end.dy - arrowLength * math.sin(angle + arrowAngle),
    );
    canvas.drawLine(end, p1, paint);
    canvas.drawLine(end, p2, paint);

    // Start Arrow Head if double arrow
    if (isDouble) {
      final p3 = Offset(
        start.dx + arrowLength * math.cos(angle - arrowAngle),
        start.dy + arrowLength * math.sin(angle - arrowAngle),
      );
      final p4 = Offset(
        start.dx + arrowLength * math.cos(angle + arrowAngle),
        start.dy + arrowLength * math.sin(angle + arrowAngle),
      );
      canvas.drawLine(start, p3, paint);
      canvas.drawLine(start, p4, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset start, Offset end, Paint paint, Paint? fillPaint) {
    final rect = Rect.fromPoints(start, end);
    final center = rect.center;
    final rOuter = math.min(rect.width, rect.height) / 2;
    final rInner = rOuter * 0.45;

    final path = Path();
    for (int i = 0; i < 10; i++) {
      final r = i.isEven ? rOuter : rInner;
      final angle = i * math.pi / 5 - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    if (fillPaint != null) canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);
  }

  void _drawSpeechBubble(Canvas canvas, Offset start, Offset end, Paint paint, Paint? fillPaint) {
    final rect = Rect.fromPoints(start, end);
    final bubbleRect = Rect.fromLTWH(
      rect.left,
      rect.top,
      rect.width,
      rect.height * 0.8,
    );
    final rrect = RRect.fromRectAndRadius(bubbleRect, const Radius.circular(16));

    final path = Path()
      ..addRRect(rrect)
      ..moveTo(bubbleRect.left + 30, bubbleRect.bottom)
      ..lineTo(bubbleRect.left + 15, rect.bottom)
      ..lineTo(bubbleRect.left + 50, bubbleRect.bottom);

    if (fillPaint != null) canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);
  }

  void _paintTextAnnotation(Canvas canvas, TextAnnotation annotation) {
    final textSpan = TextSpan(
      text: annotation.text,
      style: TextStyle(
        color: annotation.color,
        fontSize: annotation.fontSize,
        fontWeight: annotation.isBold ? FontWeight.bold : FontWeight.normal,
        fontStyle: annotation.isItalic ? FontStyle.italic : FontStyle.normal,
      ),
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    )..layout();

    final position = annotation.position;

    // Optional background pill
    if (annotation.backgroundColor != null) {
      final bgRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          position.dx - 6,
          position.dy - 4,
          textPainter.width + 12,
          textPainter.height + 8,
        ),
        const Radius.circular(6),
      );
      final bgPaint = Paint()..color = annotation.backgroundColor!;
      canvas.drawRRect(bgRect, bgPaint);
    }

    textPainter.paint(canvas, position);
  }

  void _paintHoverIndicator(Canvas canvas, Offset hoverPosition) {
    final hoverPaint = Paint()
      ..color = activeColor.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final centerDotPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;

    final radius = (6.0 * (currentPressure * 1.5)).clamp(4.0, 16.0);
    canvas.drawCircle(hoverPosition, radius, hoverPaint);
    canvas.drawCircle(hoverPosition, 2.0, centerDotPaint);
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) {
    return true;
  }
}
