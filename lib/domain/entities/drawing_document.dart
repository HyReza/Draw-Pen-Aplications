import 'dart:typed_data';
import 'drawing_stroke.dart';
import 'drawing_shape.dart';
import 'text_annotation.dart';
import 'canvas_background.dart';

class DrawingDocument {
  final String id;
  final String title;
  final List<DrawingStroke> strokes;
  final List<DrawingShape> shapes;
  final List<TextAnnotation> textAnnotations;
  final CanvasBackground background;
  final Uint8List? thumbnailBytes;
  final DateTime createdAt;
  final DateTime updatedAt;

  DrawingDocument({
    String? id,
    required this.title,
    this.strokes = const [],
    this.shapes = const [],
    this.textAnnotations = const [],
    this.background = const CanvasBackground(),
    this.thumbnailBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? 'doc_${DateTime.now().millisecondsSinceEpoch}',
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  DrawingDocument copyWith({
    String? id,
    String? title,
    List<DrawingStroke>? strokes,
    List<DrawingShape>? shapes,
    List<TextAnnotation>? textAnnotations,
    CanvasBackground>? background,
    Uint8List? thumbnailBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DrawingDocument(
      id: id ?? this.id,
      title: title ?? this.title,
      strokes: strokes ?? this.strokes,
      shapes: shapes ?? this.shapes,
      textAnnotations: textAnnotations ?? this.textAnnotations,
      background: background ?? this.background,
      thumbnailBytes: thumbnailBytes ?? this.thumbnailBytes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'strokes': strokes.map((s) => s.toJson()).toList(),
      'shapes': shapes.map((s) => s.toJson()).toList(),
      'textAnnotations': textAnnotations.map((t) => t.toJson()).toList(),
      'background': background.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DrawingDocument.fromJson(Map<String, dynamic> json) {
    return DrawingDocument(
      id: json['id'] as String?,
      title: json['title'] as String? ?? 'Untitled Note',
      strokes: (json['strokes'] as List<dynamic>?)
              ?.map((s) => DrawingStroke.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      shapes: (json['shapes'] as List<dynamic>?)
              ?.map((s) => DrawingShape.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      textAnnotations: (json['textAnnotations'] as List<dynamic>?)
              ?.map((t) => TextAnnotation.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
      background: json['background'] != null
          ? CanvasBackground.fromJson(json['background'] as Map<String, dynamic>)
          : const CanvasBackground(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }
}
