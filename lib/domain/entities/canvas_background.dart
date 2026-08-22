import 'package:flutter/material.dart';

enum BackgroundType {
  transparent, // Overlay above active screen
  whiteboard,  // Plain white canvas
  blackboard,  // Dark OLED black canvas
  grid,        // Math squared grid
  dotGrid,     // Bullet journal dot grid
  ruled,       // Lined notebook paper
  isometric,   // 3D engineering grid
}

class CanvasBackground {
  final BackgroundType type;
  final double gridSize;
  final Color? customColor;

  const CanvasBackground({
    this.type = BackgroundType.transparent,
    this.gridSize = 30.0,
    this.customColor,
  });

  CanvasBackground copyWith({
    BackgroundType? type,
    double? gridSize,
    Color? customColor,
  }) {
    return CanvasBackground(
      type: type ?? this.type,
      gridSize: gridSize ?? this.gridSize,
      customColor: customColor ?? this.customColor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'gridSize': gridSize,
      'customColor': customColor?.value,
    };
  }

  factory CanvasBackground.fromJson(Map<String, dynamic> json) {
    return CanvasBackground(
      type: BackgroundType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BackgroundType.transparent,
      ),
      gridSize: (json['gridSize'] as num?)?.toDouble() ?? 30.0,
      customColor: json['customColor'] != null
          ? Color(json['customColor'] as int)
          : null,
    );
  }
}
