import 'dart:ui';
import 'shape_type.dart';

class DrawingShape {
  final String id;
  final ShapeType type;
  final Offset startPoint;
  final Offset endPoint;
  final Color color;
  final double strokeWidth;
  final bool isFilled;
  final Color? fillColor;

  DrawingShape({
    String? id,
    required this.type,
    required this.startPoint,
    required this.endPoint,
    required this.color,
    this.strokeWidth = 3.0,
    this.isFilled = false,
    this.fillColor,
  }) : id = id ?? 'shape_${DateTime.now().microsecondsSinceEpoch}';

  DrawingShape copyWith({
    String? id,
    ShapeType? type,
    Offset? startPoint,
    Offset? endPoint,
    Color? color,
    double? strokeWidth,
    bool? isFilled,
    Color? fillColor,
  }) {
    return DrawingShape(
      id: id ?? this.id,
      type: type ?? this.type,
      startPoint: startPoint ?? this.startPoint,
      endPoint: endPoint ?? this.endPoint,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      isFilled: isFilled ?? this.isFilled,
      fillColor: fillColor ?? this.fillColor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'startX': startPoint.dx,
      'startY': startPoint.dy,
      'endX': endPoint.dx,
      'endY': endPoint.dy,
      'color': color.value,
      'strokeWidth': strokeWidth,
      'isFilled': isFilled,
      'fillColor': fillColor?.value,
    };
  }

  factory DrawingShape.fromJson(Map<String, dynamic> json) {
    return DrawingShape(
      id: json['id'] as String?,
      type: ShapeType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ShapeType.line,
      ),
      startPoint: Offset(
        (json['startX'] as num).toDouble(),
        (json['startY'] as num).toDouble(),
      ),
      endPoint: Offset(
        (json['endX'] as num).toDouble(),
        (json['endY'] as num).toDouble(),
      ),
      color: Color(json['color'] as int),
      strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 3.0,
      isFilled: json['isFilled'] as bool? ?? false,
      fillColor: json['fillColor'] != null ? Color(json['fillColor'] as int) : null,
    );
  }
}
