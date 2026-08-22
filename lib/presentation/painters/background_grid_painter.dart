import 'package:flutter/material.dart';
import '../../domain/entities/canvas_background.dart';

class BackgroundGridPainter extends CustomPainter {
  final CanvasBackground background;

  BackgroundGridPainter({required this.background});

  @override
  void paint(Canvas canvas, Size size) {
    if (background.type == BackgroundType.transparent) {
      return; // Fully transparent for screen overlay
    }

    final isBlackboard = background.type == BackgroundType.blackboard;
    final bgColor = isBlackboard ? const Color(0xFF121214) : Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = bgColor);

    final linePaint = Paint()
      ..color = isBlackboard
          ? Colors.white.withOpacity(0.12)
          : Colors.black.withOpacity(0.08)
      ..strokeWidth = 1.0;

    final dotPaint = Paint()
      ..color = isBlackboard
          ? Colors.white.withOpacity(0.2)
          : Colors.black.withOpacity(0.18)
      ..style = PaintingStyle.fill;

    final step = background.gridSize;

    switch (background.type) {
      case BackgroundType.grid:
        // Horizontal lines
        for (double y = 0; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
        }
        // Vertical lines
        for (double x = 0; x < size.width; x += step) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
        }
        break;

      case BackgroundType.dotGrid:
        for (double y = step; y < size.height; y += step) {
          for (double x = step; x < size.width; x += step) {
            canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
          }
        }
        break;

      case BackgroundType.ruled:
        for (double y = step; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
        }
        break;

      case BackgroundType.isometric:
        // Draw 30/60 degree isometric triangles
        for (double y = 0; y < size.height; y += step) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
        }
        for (double x = -size.height; x < size.width + size.height; x += step * 1.732) {
          canvas.drawLine(Offset(x, 0), Offset(x + size.height * 0.577, size.height), linePaint);
          canvas.drawLine(Offset(x, 0), Offset(x - size.height * 0.577, size.height), linePaint);
        }
        break;

      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant BackgroundGridPainter oldDelegate) {
    return oldDelegate.background.type != background.type ||
        oldDelegate.background.gridSize != background.gridSize;
  }
}
