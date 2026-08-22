import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_pen_draw/core/utils/bezier_curve.dart';
import 'package:focus_pen_draw/core/utils/shape_recognizer.dart';
import 'package:focus_pen_draw/domain/entities/drawing_stroke.dart';
import 'package:focus_pen_draw/domain/entities/drawing_tool.dart';
import 'package:focus_pen_draw/domain/entities/shape_type.dart';
import 'package:focus_pen_draw/domain/entities/text_annotation.dart';
import 'package:focus_pen_draw/presentation/state/drawing_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BezierCurveUtils Tests', () {
    test('generateSmoothPath should return valid Path for points', () {
      final points = [
        const Offset(10, 10),
        const Offset(20, 30),
        const Offset(40, 50),
        const Offset(80, 100),
      ];
      final path = BezierCurveUtils.generateSmoothPath(points);
      expect(path, isNotNull);
      final bounds = path.getBounds();
      expect(bounds.left, greaterThanOrEqualTo(10));
      expect(bounds.top, greaterThanOrEqualTo(10));
    });
  });

  group('ShapeRecognizer Tests', () {
    test('detectShape should recognize straight line when points are aligned', () {
      final straightPoints = List.generate(20, (i) => Offset(i * 10.0, i * 10.0));
      final detected = ShapeRecognizer.detectShape(straightPoints, const Color(0xFF007AFF), 4.0);

      expect(detected, isNotNull);
      expect(detected!.type, equals(ShapeType.line));
    });

    test('detectShape should recognize closed box/rectangle', () {
      final boxPoints = <Offset>[
        const Offset(10, 10),
        const Offset(100, 10),
        const Offset(100, 50),
        const Offset(10, 50),
        const Offset(10, 10), // closed loop
      ];
      // Interpolate points
      final expandedPoints = <Offset>[];
      for (int i = 0; i < boxPoints.length - 1; i++) {
        final p0 = boxPoints[i];
        final p1 = boxPoints[i + 1];
        for (double t = 0; t <= 1.0; t += 0.25) {
          expandedPoints.add(Offset(
            p0.dx + (p1.dx - p0.dx) * t,
            p0.dy + (p1.dy - p0.dy) * t,
          ));
        }
      }

      final detected = ShapeRecognizer.detectShape(expandedPoints, const Color(0xFF007AFF), 4.0);
      expect(detected, isNotNull);
    });
  });

  group('DrawingController Tests', () {
    late DrawingController controller;

    setUp(() {
      controller = DrawingController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('Initial state should have default values', () {
      expect(controller.state.selectedTool, equals(DrawingToolType.pen));
      expect(controller.state.strokes, isEmpty);
      expect(controller.state.undoStack, isEmpty);
      expect(controller.state.canUndo, isFalse);
    });

    test('Drawing lifecycle: down -> move -> up records a stroke', () {
      controller.onPointerDown(const PointerDownEvent(
        position: Offset(100, 100),
        pressure: 0.8,
        kind: PointerDeviceKind.stylus,
      ));

      expect(controller.state.isDrawing, isTrue);
      expect(controller.state.currentStroke, isNotNull);
      expect(controller.state.currentStroke!.points.length, equals(1));

      controller.onPointerMove(const PointerMoveEvent(
        position: Offset(120, 130),
        pressure: 0.9,
        kind: PointerDeviceKind.stylus,
      ));

      expect(controller.state.currentStroke!.points.length, equals(2));

      controller.onPointerUp(const PointerUpEvent(
        position: Offset(150, 160),
        kind: PointerDeviceKind.stylus,
      ));

      expect(controller.state.isDrawing, isFalse);
      expect(controller.state.currentStroke, isNull);
      expect(controller.state.strokes.length, equals(1));
      expect(controller.state.canUndo, isTrue);
    });

    test('Undo and Redo stack works correctly', () {
      // Create first stroke
      controller.onPointerDown(const PointerDownEvent(position: Offset(10, 10)));
      controller.onPointerUp(const PointerUpEvent(position: Offset(10, 10)));

      // Create second stroke
      controller.onPointerDown(const PointerDownEvent(position: Offset(20, 20)));
      controller.onPointerUp(const PointerUpEvent(position: Offset(20, 20)));

      expect(controller.state.strokes.length, equals(2));

      // Undo 1 stroke
      controller.undo();
      expect(controller.state.strokes.length, equals(1));
      expect(controller.state.canRedo, isTrue);

      // Redo
      controller.redo();
      expect(controller.state.strokes.length, equals(2));
      expect(controller.state.canRedo, isFalse);
    });

    test('Stroke Eraser removes stroke when touching within threshold', () {
      // Draw a stroke at (100, 100)
      controller.onPointerDown(const PointerDownEvent(position: Offset(100, 100)));
      controller.onPointerUp(const PointerUpEvent(position: Offset(100, 100)));
      expect(controller.state.strokes.length, equals(1));

      // Switch to Stroke Eraser & touch at (105, 105)
      controller.setTool(DrawingToolType.strokeEraser);
      controller.onPointerDown(const PointerDownEvent(position: Offset(105, 105)));

      expect(controller.state.strokes, isEmpty);
    });

    test('Text annotations can be added and removed', () {
      final anno = TextAnnotation(
        text: 'Catatan penting',
        position: const Offset(50, 50),
        color: const Color(0xFFFFFFFF),
      );

      controller.addTextAnnotation(anno);
      expect(controller.state.textAnnotations.length, equals(1));
      expect(controller.state.textAnnotations.first.text, equals('Catatan penting'));

      controller.removeTextAnnotation(anno.id);
      expect(controller.state.textAnnotations, isEmpty);
    });

    test('Clear canvas resets strokes and shapes', () {
      controller.onPointerDown(const PointerDownEvent(position: Offset(10, 10)));
      controller.onPointerUp(const PointerUpEvent(position: Offset(10, 10)));
      expect(controller.state.strokes.length, equals(1));

      controller.clearCanvas();
      expect(controller.state.strokes, isEmpty);
      expect(controller.state.shapes, isEmpty);
      expect(controller.state.textAnnotations, isEmpty);
    });
  });
}
