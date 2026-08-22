import 'dart:math' as math;
import 'dart:ui';
import '../../domain/entities/shape_type.dart';
import '../../domain/entities/drawing_shape.dart';

/// Intelligent heuristic shape recognition engine to convert hand doodles into neat vectors.
class ShapeRecognizer {
  ShapeRecognizer._();

  /// Attempts to recognize a geometric shape from a continuous sequence of points.
  /// Returns a [DrawingShape] if high confidence match is detected, otherwise returns null.
  static DrawingShape? detectShape(List<Offset> points, Color color, double strokeWidth) {
    if (points.length < 8) return null;

    final start = points.first;
    final end = points.last;
    final totalLength = _calculatePathLength(points);
    final directDistance = (end - start).distance;

    // 1. Check for Straight Line
    // If the direct distance is close to the total path length (ratio > 0.92)
    if (directDistance > 40 && (directDistance / totalLength) > 0.92) {
      return DrawingShape(
        type: ShapeType.line,
        startPoint: start,
        endPoint: end,
        color: color,
        strokeWidth: strokeWidth,
      );
    }

    // 2. Check for Closed Loop (Circle or Rectangle)
    final isClosed = directDistance < 35 || (directDistance / totalLength < 0.15);
    if (isClosed) {
      final bounds = _calculateBoundingBox(points);
      if (bounds.width < 20 || bounds.height < 20) return null;

      final aspectRatio = bounds.width / bounds.height;

      // Check if it's close to a circle / ellipse
      final center = bounds.center;
      final avgRadius = (bounds.width + bounds.height) / 4;
      double radiusVariance = 0.0;
      for (final p in points) {
        final dist = (p - center).distance;
        radiusVariance += (dist - avgRadius).abs();
      }
      radiusVariance /= points.length;

      // If radius variance is low and aspect ratio is reasonably square -> Circle / Ellipse
      if (radiusVariance < avgRadius * 0.35) {
        if (aspectRatio > 0.8 && aspectRatio < 1.25) {
          return DrawingShape(
            type: ShapeType.circle,
            startPoint: bounds.topLeft,
            endPoint: bounds.bottomRight,
            color: color,
            strokeWidth: strokeWidth,
          );
        } else {
          return DrawingShape(
            type: ShapeType.ellipse,
            startPoint: bounds.topLeft,
            endPoint: bounds.bottomRight,
            color: color,
            strokeWidth: strokeWidth,
          );
        }
      }

      // Check for Rectangle / Box
      return DrawingShape(
        type: ShapeType.rectangle,
        startPoint: bounds.topLeft,
        endPoint: bounds.bottomRight,
        color: color,
        strokeWidth: strokeWidth,
      );
    }

    return null;
  }

  static double _calculatePathLength(List<Offset> points) {
    double length = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      length += (points[i + 1] - points[i]).distance;
    }
    return math.max(length, 1.0);
  }

  static Rect _calculateBoundingBox(List<Offset> points) {
    double minX = points.first.dx;
    double maxX = points.first.dx;
    double minY = points.first.dy;
    double maxY = points.first.dy;

    for (final p in points) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }

    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }
}
