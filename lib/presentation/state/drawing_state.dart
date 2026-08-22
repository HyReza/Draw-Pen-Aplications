import 'dart:ui';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/drawing_stroke.dart';
import '../../domain/entities/drawing_tool.dart';
import '../../domain/entities/shape_type.dart';
import '../../domain/entities/drawing_shape.dart';
import '../../domain/entities/text_annotation.dart';
import '../../domain/entities/canvas_background.dart';

class DrawingState {
  final List<DrawingStroke> strokes;
  final List<DrawingStroke> undoStack;
  final List<DrawingStroke> redoStack;
  final DrawingStroke? currentStroke;
  final List<DrawingStroke> laserStrokes;
  final List<DrawingShape> shapes;
  final List<TextAnnotation> textAnnotations;

  // Active Tool Settings
  final DrawingToolType selectedTool;
  final Color selectedColor;
  final double strokeWidth;
  final double opacity;
  final ShapeType selectedShapeType;
  final CanvasBackground background;

  // Interaction State
  final bool isDrawing;
  final bool stylusOnlyMode;
  final bool pressureSensitivityEnabled;
  final bool autoShapeSnapEnabled;
  final Offset? activeStylusHoverPosition;
  final double currentPressure;

  const DrawingState({
    this.strokes = const [],
    this.undoStack = const [],
    this.redoStack = const [],
    this.currentStroke,
    this.laserStrokes = const [],
    this.shapes = const [],
    this.textAnnotations = const [],
    this.selectedTool = DrawingToolType.pen,
    this.selectedColor = AppColors.primary,
    this.strokeWidth = AppConstants.defaultStrokeWidth,
    this.opacity = 1.0,
    this.selectedShapeType = ShapeType.line,
    this.background = const CanvasBackground(),
    this.isDrawing = false,
    this.stylusOnlyMode = false,
    this.pressureSensitivityEnabled = true,
    this.autoShapeSnapEnabled = true,
    this.activeStylusHoverPosition,
    this.currentPressure = 0.5,
  });

  bool get canUndo => strokes.isNotEmpty || shapes.isNotEmpty || textAnnotations.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  DrawingState copyWith({
    List<DrawingStroke>? strokes,
    List<DrawingStroke>? undoStack,
    List<DrawingStroke>? redoStack,
    DrawingStroke? currentStroke,
    bool clearCurrentStroke = false,
    List<DrawingStroke>? laserStrokes,
    List<DrawingShape>? shapes,
    List<TextAnnotation>? textAnnotations,
    DrawingToolType? selectedTool,
    Color? selectedColor,
    double? strokeWidth,
    double? opacity,
    ShapeType? selectedShapeType,
    CanvasBackground>? background,
    bool? isDrawing,
    bool? stylusOnlyMode,
    bool? pressureSensitivityEnabled,
    bool? autoShapeSnapEnabled,
    Offset? activeStylusHoverPosition,
    bool clearHoverPosition = false,
    double? currentPressure,
  }) {
    return DrawingState(
      strokes: strokes ?? this.strokes,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      currentStroke: clearCurrentStroke ? null : (currentStroke ?? this.currentStroke),
      laserStrokes: laserStrokes ?? this.laserStrokes,
      shapes: shapes ?? this.shapes,
      textAnnotations: textAnnotations ?? this.textAnnotations,
      selectedTool: selectedTool ?? this.selectedTool,
      selectedColor: selectedColor ?? this.selectedColor,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      opacity: opacity ?? this.opacity,
      selectedShapeType: selectedShapeType ?? this.selectedShapeType,
      background: background ?? this.background,
      isDrawing: isDrawing ?? this.isDrawing,
      stylusOnlyMode: stylusOnlyMode ?? this.stylusOnlyMode,
      pressureSensitivityEnabled: pressureSensitivityEnabled ?? this.pressureSensitivityEnabled,
      autoShapeSnapEnabled: autoShapeSnapEnabled ?? this.autoShapeSnapEnabled,
      activeStylusHoverPosition: clearHoverPosition
          ? null
          : (activeStylusHoverPosition ?? this.activeStylusHoverPosition),
      currentPressure: currentPressure ?? this.currentPressure,
    );
  }
}
