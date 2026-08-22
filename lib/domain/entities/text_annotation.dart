import 'dart:ui';

class TextAnnotation {
  final String id;
  final String text;
  final Offset position;
  final Color color;
  final double fontSize;
  final Color? backgroundColor;
  final bool isBold;
  final bool isItalic;

  TextAnnotation({
    String? id,
    required this.text,
    required this.position,
    required this.color,
    this.fontSize = 18.0,
    this.backgroundColor,
    this.isBold = false,
    this.isItalic = false,
  }) : id = id ?? 'text_${DateTime.now().microsecondsSinceEpoch}';

  TextAnnotation copyWith({
    String? id,
    String? text,
    Offset? position,
    Color? color,
    double? fontSize,
    Color? backgroundColor,
    bool? isBold,
    bool? isItalic,
  }) {
    return TextAnnotation(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      color: color ?? this.color,
      fontSize: fontSize ?? this.fontSize,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'x': position.dx,
      'y': position.dy,
      'color': color.value,
      'fontSize': fontSize,
      'backgroundColor': backgroundColor?.value,
      'isBold': isBold,
      'isItalic': isItalic,
    };
  }

  factory TextAnnotation.fromJson(Map<String, dynamic> json) {
    return TextAnnotation(
      id: json['id'] as String?,
      text: json['text'] as String? ?? '',
      position: Offset(
        (json['x'] as num).toDouble(),
        (json['y'] as num).toDouble(),
      ),
      color: Color(json['color'] as int),
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18.0,
      backgroundColor: json['backgroundColor'] != null
          ? Color(json['backgroundColor'] as int)
          : null,
      isBold: json['isBold'] as bool? ?? false,
      isItalic: json['isItalic'] as bool? ?? false,
    );
  }
}
