import 'dart:ui';

/// High-performance smoothing algorithms for digitizer stylus strokes.
class BezierCurveUtils {
  BezierCurveUtils._();

  /// Generates a smooth quadratic Bézier path through a list of points.
  static Path generateSmoothPath(List<Offset> points) {
    final path = Path();
    if (points.isEmpty) return path;
    if (points.length == 1) {
      path.addOval(Rect.fromCircle(center: points.first, radius: 0.5));
      return path;
    }

    path.moveTo(points[0].dx, points[0].dy);

    if (points.length == 2) {
      path.lineTo(points[1].dx, points[1].dy);
      return path;
    }

    for (int i = 1; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midPoint = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      path.quadraticBezierTo(p0.dx, p0.dy, midPoint.dx, midPoint.dy);
    }

    // Connect to the final point
    path.lineTo(points.last.dx, points.last.dy);
    return path;
  }

  /// Calculates interpolated mid-points for dynamic variable-width stroke segments.
  static List<Offset> computeMidPoints(List<Offset> points) {
    if (points.length < 2) return points;
    final List<Offset> midPoints = [];
    for (int i = 0; i < points.length - 1; i++) {
      midPoints.add(Offset(
        (points[i].dx + points[i + 1].dx) / 2,
        (points[i].dy + points[i + 1].dy) / 2,
      ));
    }
    return midPoints;
  }
}
