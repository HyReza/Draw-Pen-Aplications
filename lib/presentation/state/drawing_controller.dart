import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/shape_recognizer.dart';
import '../../domain/entities/drawing_stroke.dart';
import '../../domain/entities/drawing_tool.dart';
import '../../domain/entities/shape_type.dart';
import '../../domain/entities/stroke_point.dart';
import '../../domain/entities/drawing_shape.dart';
import '../../domain/entities/text_annotation.dart';
import '../../domain/entities/canvas_background.dart';
import 'drawing_state.dart';

class DrawingController extends ChangeNotifier {
  DrawingState _state = const DrawingState();
  DrawingState get state => _state;

  Timer? _shapeHoldTimer;
  Timer? _laserDecayTimer;
  Offset? _lastTouchPosition;

  // Track previous tool for temporary stylus button toggles (e.g. holding button for eraser)
  DrawingToolType? _previousTool;

  DrawingController() {
    _startLaserDecayLoop();
  }

  @override
  void dispose() {
    _shapeHoldTimer?.cancel();
    _laserDecayTimer?.cancel();
    super.dispose();
  }

  void _startLaserDecayLoop() {
    _laserDecayTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_state.laserStrokes.isNotEmpty) {
        final now = DateTime.now();
        final remaining = _state.laserStrokes.where((stroke) {
          final age = now.difference(stroke.createdAt);
          return age < AppConstants.laserDuration;
        }).toList();

        if (remaining.length != _state.laserStrokes.length) {
          _state = _state.copyWith(laserStrokes: remaining);
          notifyListeners();
        }
      }
    });
  }

  // ==========================================
  // TOOL SELECTION & CONFIGURATION
  // ==========================================

  void setTool(DrawingToolType tool) {
    if (_state.selectedTool == tool) return;
    _state = _state.copyWith(selectedTool: tool);
    notifyListeners();
  }

  void setColor(Color color) {
    _state = _state.copyWith(selectedColor: color);
    notifyListeners();
  }

  void setStrokeWidth(double width) {
    _state = _state.copyWith(strokeWidth: width.clamp(AppConstants.minStrokeWidth, AppConstants.maxStrokeWidth));
    notifyListeners();
  }

  void setOpacity(double opacity) {
    _state = _state.copyWith(opacity: opacity.clamp(0.1, 1.0));
    notifyListeners();
  }

  void setShapeType(ShapeType shapeType) {
    _state = _state.copyWith(
      selectedShapeType: shapeType,
      selectedTool: DrawingToolType.shape,
    );
    notifyListeners();
  }

  void setBackground(CanvasBackground background) {
    _state = _state.copyWith(background: background);
    notifyListeners();
  }

  void toggleStylusOnlyMode() {
    _state = _state.copyWith(stylusOnlyMode: !_state.stylusOnlyMode);
    notifyListeners();
  }

  void togglePressureSensitivity() {
    _state = _state.copyWith(pressureSensitivityEnabled: !_state.pressureSensitivityEnabled);
    notifyListeners();
  }

  void toggleAutoShapeSnap() {
    _state = _state.copyWith(autoShapeSnapEnabled: !_state.autoShapeSnapEnabled);
    notifyListeners();
  }

  // ==========================================
  // STYLUS BUTTON SHORTCUTS
  // ==========================================

  void onStylusButtonTrigger(String button, bool isDown) {
    if (button == 'secondary') {
      // Toggle / Hold Eraser
      if (isDown) {
        _previousTool = _state.selectedTool;
        setTool(DrawingToolType.strokeEraser);
      } else if (_previousTool != null) {
        setTool(_previousTool!);
        _previousTool = null;
      }
    } else if (button == 'primary' && isDown) {
      // Primary button: Undo
      undo();
    }
  }

  // ==========================================
  // POINTER & TOUCH EVENT HANDLING
  // ==========================================

  void onPointerHover(PointerHoverEvent event) {
    if (event.kind == PointerDeviceKind.stylus || event.kind == PointerDeviceKind.invertedStylus) {
      _state = _state.copyWith(
        activeStylusHoverPosition: event.localPosition,
        currentPressure: event.pressure > 0 ? event.pressure : 0.5,
      );
      notifyListeners();
    }
  }

  void onPointerDown(PointerDownEvent event) {
    // Palm Rejection: If stylus-only mode is enabled and touch is finger, ignore
    if (_state.stylusOnlyMode && event.kind == PointerDeviceKind.touch) {
      return;
    }

    // Inverted stylus tip (hardware eraser) automatic detection
    if (event.kind == PointerDeviceKind.invertedStylus && _state.selectedTool != DrawingToolType.pixelEraser && _state.selectedTool != DrawingToolType.strokeEraser) {
      _previousTool = _state.selectedTool;
      setTool(DrawingToolType.strokeEraser);
    }

    final position = event.localPosition;
    _lastTouchPosition = position;
    final pressure = _state.pressureSensitivityEnabled && event.pressure > 0.0
        ? event.pressure
        : 0.5;

    final firstPoint = StrokePoint(
      offset: position,
      pressure: pressure,
      tilt: event.tilt,
      timestamp: DateTime.now(),
    );

    // 1. Eraser Tools Handling
    if (_state.selectedTool == DrawingToolType.strokeEraser) {
      _performStrokeEraser(position);
      return;
    } else if (_state.selectedTool == DrawingToolType.pixelEraser) {
      _performPixelEraser(position);
      return;
    }

    // 2. Shape Tool Handling
    if (_state.selectedTool == DrawingToolType.shape) {
      final newShape = DrawingShape(
        type: _state.selectedShapeType,
        startPoint: position,
        endPoint: position,
        color: _effectiveColor,
        strokeWidth: _state.strokeWidth,
      );
      _state = _state.copyWith(
        shapes: [..._state.shapes, newShape],
        isDrawing: true,
        currentPressure: pressure,
      );
      notifyListeners();
      return;
    }

    // 3. Drawing Stroke Tools (Pen, Highlighter, Pencil, Laser, etc.)
    final isLaser = _state.selectedTool == DrawingToolType.laser;
    final blendMode = _state.selectedTool == DrawingToolType.highlighter
        ? BlendMode.srcOver
        : BlendMode.srcOver;

    final stroke = DrawingStroke(
      points: [firstPoint],
      color: _effectiveColor,
      strokeWidth: _effectiveStrokeWidth(pressure),
      tool: _state.selectedTool,
      blendMode: blendMode,
      isLaser: isLaser,
    );

    _state = _state.copyWith(
      currentStroke: stroke,
      isDrawing: true,
      currentPressure: pressure,
    );
    notifyListeners();

    // Start auto-shape hold detector
    if (_state.autoShapeSnapEnabled && !isLaser && _state.selectedTool == DrawingToolType.pen) {
      _startShapeHoldTimer();
    }
  }

  void onPointerMove(PointerMoveEvent event) {
    if (!_state.isDrawing && _state.selectedTool != DrawingToolType.strokeEraser && _state.selectedTool != DrawingToolType.pixelEraser) {
      return;
    }

    final position = event.localPosition;
    _lastTouchPosition = position;
    final pressure = _state.pressureSensitivityEnabled && event.pressure > 0.0
        ? event.pressure
        : 0.5;

    // 1. Eraser Handling
    if (_state.selectedTool == DrawingToolType.strokeEraser) {
      _performStrokeEraser(position);
      return;
    } else if (_state.selectedTool == DrawingToolType.pixelEraser) {
      _performPixelEraser(position);
      return;
    }

    // 2. Shape Dragging
    if (_state.selectedTool == DrawingToolType.shape && _state.shapes.isNotEmpty) {
      final updatedShapes = List<DrawingShape>.from(_state.shapes);
      final lastShape = updatedShapes.removeLast();
      updatedShapes.add(lastShape.copyWith(endPoint: position));
      _state = _state.copyWith(shapes: updatedShapes);
      notifyListeners();
      return;
    }

    // 3. Regular Stroke Update
    final current = _state.currentStroke;
    if (current == null) return;

    final newPoint = StrokePoint(
      offset: position,
      pressure: pressure,
      tilt: event.tilt,
      timestamp: DateTime.now(),
    );

    final updatedPoints = List<StrokePoint>.from(current.points)..add(newPoint);
    final updatedStroke = current.copyWith(points: updatedPoints);

    _state = _state.copyWith(
      currentStroke: updatedStroke,
      currentPressure: pressure,
    );
    notifyListeners();

    // Reset shape snap timer on move
    if (_state.autoShapeSnapEnabled && _state.selectedTool == DrawingToolType.pen) {
      _startShapeHoldTimer();
    }
  }

  void onPointerUp(PointerUpEvent event) {
    _shapeHoldTimer?.cancel();

    if (_previousTool != null && event.kind == PointerDeviceKind.invertedStylus) {
      setTool(_previousTool!);
      _previousTool = null;
    }

    final current = _state.currentStroke;
    if (current != null) {
      if (current.isLaser) {
        _state = _state.copyWith(
          laserStrokes: [..._state.laserStrokes, current],
          clearCurrentStroke: true,
          isDrawing: false,
        );
      } else {
        _state = _state.copyWith(
          strokes: [..._state.strokes, current],
          redoStack: [], // clear redo stack on new action
          clearCurrentStroke: true,
          isDrawing: false,
        );
      }
      notifyListeners();
    } else {
      _state = _state.copyWith(isDrawing: false);
      notifyListeners();
    }
  }

  void onPointerCancel(PointerCancelEvent event) {
    _shapeHoldTimer?.cancel();
    _state = _state.copyWith(clearCurrentStroke: true, isDrawing: false);
    notifyListeners();
  }

  // ==========================================
  // SHAPE AUTO-SNAP RECOGNITION
  // ==========================================

  void _startShapeHoldTimer() {
    _shapeHoldTimer?.cancel();
    _shapeHoldTimer = Timer(AppConstants.shapeHoldThreshold, () {
      final current = _state.currentStroke;
      if (current == null || current.points.length < 10) return;

      final offsets = current.points.map((p) => p.offset).toList();
      final detected = ShapeRecognizer.detectShape(offsets, current.color, current.strokeWidth);

      if (detected != null) {
        // Replace current stroke with detected perfect geometric shape!
        _state = _state.copyWith(
          shapes: [..._state.shapes, detected],
          clearCurrentStroke: true,
          isDrawing: false,
        );
        notifyListeners();
      }
    });
  }

  // ==========================================
  // ERASER LOGIC
  // ==========================================

  void _performStrokeEraser(Offset touch) {
    const threshold = 25.0;
    bool modified = false;

    // Check strokes
    final remainingStrokes = _state.strokes.where((stroke) {
      for (final p in stroke.points) {
        if ((p.offset - touch).distance <= threshold) {
          modified = true;
          return false; // delete this stroke
        }
      }
      return true;
    }).toList();

    // Check shapes
    final remainingShapes = _state.shapes.where((shape) {
      final startDist = (shape.startPoint - touch).distance;
      final endDist = (shape.endPoint - touch).distance;
      if (startDist <= threshold || endDist <= threshold) {
        modified = true;
        return false;
      }
      return true;
    }).toList();

    if (modified) {
      _state = _state.copyWith(
        strokes: remainingStrokes,
        shapes: remainingShapes,
      );
      notifyListeners();
    }
  }

  void _performPixelEraser(Offset touch) {
    const eraserRadius = AppConstants.defaultEraserRadius;
    bool modified = false;
    final List<DrawingStroke> newStrokes = [];

    for (final stroke in _state.strokes) {
      final List<List<StrokePoint>> segments = [];
      List<StrokePoint> currentSegment = [];

      for (final pt in stroke.points) {
        if ((pt.offset - touch).distance > eraserRadius) {
          currentSegment.add(pt);
        } else {
          if (currentSegment.isNotEmpty) {
            segments.add(List.from(currentSegment));
            currentSegment.clear();
            modified = true;
          }
        }
      }
      if (currentSegment.isNotEmpty) {
        segments.add(currentSegment);
      }

      for (final seg in segments) {
        if (seg.isNotEmpty) {
          newStrokes.add(stroke.copyWith(points: seg));
        }
      }
    }

    if (modified) {
      _state = _state.copyWith(strokes: newStrokes);
      notifyListeners();
    }
  }

  // ==========================================
  // TEXT ANNOTATIONS
  // ==========================================

  void addTextAnnotation(TextAnnotation annotation) {
    _state = _state.copyWith(
      textAnnotations: [..._state.textAnnotations, annotation],
      redoStack: [],
    );
    notifyListeners();
  }

  void removeTextAnnotation(String id) {
    _state = _state.copyWith(
      textAnnotations: _state.textAnnotations.where((t) => t.id != id).toList(),
    );
    notifyListeners();
  }

  // ==========================================
  // UNDO / REDO / CLEAR
  // ==========================================

  void undo() {
    if (_state.strokes.isNotEmpty) {
      final lastStroke = _state.strokes.last;
      _state = _state.copyWith(
        strokes: _state.strokes.sublist(0, _state.strokes.length - 1),
        redoStack: [..._state.redoStack, lastStroke],
      );
      notifyListeners();
    } else if (_state.shapes.isNotEmpty) {
      _state = _state.copyWith(
        shapes: _state.shapes.sublist(0, _state.shapes.length - 1),
      );
      notifyListeners();
    } else if (_state.textAnnotations.isNotEmpty) {
      _state = _state.copyWith(
        textAnnotations: _state.textAnnotations.sublist(0, _state.textAnnotations.length - 1),
      );
      notifyListeners();
    }
  }

  void redo() {
    if (_state.redoStack.isNotEmpty) {
      final strokeToRestore = _state.redoStack.last;
      _state = _state.copyWith(
        strokes: [..._state.strokes, strokeToRestore],
        redoStack: _state.redoStack.sublist(0, _state.redoStack.length - 1),
      );
      notifyListeners();
    }
  }

  void clearCanvas() {
    if (_state.strokes.isEmpty && _state.shapes.isEmpty && _state.textAnnotations.isEmpty) return;
    _state = _state.copyWith(
      strokes: [],
      shapes: [],
      textAnnotations: [],
      laserStrokes: [],
      redoStack: [],
    );
    notifyListeners();
  }

  // ==========================================
  // PRIVATE COMPUTED HELPERS
  // ==========================================

  Color get _effectiveColor {
    if (_state.selectedTool == DrawingToolType.highlighter) {
      return _state.selectedColor.withOpacity(0.35 * _state.opacity);
    } else if (_state.selectedTool == DrawingToolType.laser) {
      return AppColors.neonPalette.first;
    }
    return _state.selectedColor.withOpacity(_state.opacity);
  }

  double _effectiveStrokeWidth(double pressure) {
    final base = _state.selectedTool == DrawingToolType.highlighter
        ? AppConstants.defaultHighlighterWidth
        : _state.strokeWidth;

    if (!_state.pressureSensitivityEnabled) return base;

    // Linear/quadratic scaling mapped to stylus pressure
    final dynamicScale = (pressure * 1.5).clamp(0.4, 2.2);
    return base * dynamicScale;
  }
}
