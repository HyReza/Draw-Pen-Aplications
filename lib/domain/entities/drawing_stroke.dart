import 'dart:ui';
import 'drawing_tool.dart';
import 'stroke_point.dart';
import 'drawing_shape.dart';

class DrawingStroke {
  final String id;
  final List<StrokePoint> points;
  final Color color;
  final double strokeWidth;
  final DrawingToolType tool;
  final BlendMode blendMode;
  final bool isLaser;
  final DrawingShape? convertedShape;
  final DateTime createdAt;

  DrawingStroke({
    String? id,
    required this.points,
    required this.color,
    required this.strokeWidth,
    required this.tool,
    this.blendMode = BlendMode.srcOver,
    this.isLaser = false,
    this.convertedShape,
    DateTime? createdAt,
  })  : id = id ?? 'stroke_${DateTime.now().microsecondsSinceEpoch}',
        createdAt = createdAt ?? DateTime.now();

  DrawingStroke copyWith({
    String? id,
    List<StrokePoint>? points,
    Color? color,
    double? strokeWidth,
    DrawingToolType? tool,
    BlendMode? blendMode,
    bool? isLaser,
    DrawingShape? convertedShape,
    DateTime? createdAt,
  }) {
    return DrawingStroke(
      id: id ?? this.id,
      points: points ?? this.points,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      tool: tool ?? this.tool,
      blendMode: blendMode ?? this.blendMode,
      isLaser: isLaser ?? this.isLaser,
      convertedShape: convertedShape ?? this.convertedShape,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'points': points.map((p) => p.toJson()).toList(),
      'color': color.value,
      'strokeWidth': strokeWidth,
      'tool': tool.name,
      'blendMode': blendMode.index,
      'isLaser': isLaser,
      'convertedShape': convertedShape?.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DrawingStroke.fromJson(Map<String, dynamic> json) {
    return DrawingStroke(
      id: json['id'] as String?,
      points: (json['points'] as List<dynamic>?)
              ?.map((p) => StrokePoint.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      color: Color(json['color'] as int),
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 4.0,
      tool: DrawingToolType.values.firstWhere(
        (e) => e.name == json['tool'],
        orElse: () => DrawingToolType.pen,
      ),
      blendMode: json['blendMode'] != null
          ? BlendMode.values[json['blendMode'] as int]
          : BlendMode.srcOver,
      isLaser: json['isLaser'] as bool? ?? false,
      convertedShape: json['convertedShape'] != null
          ? DrawingShape.fromJson(json['convertedShape'] as Map<String, dynamic>)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}
