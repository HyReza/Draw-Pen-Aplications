import 'dart:ui';

/// Individual coordinate point with hardware stylus pressure and tilt
class StrokePoint {
  final Offset offset;
  final double pressure; // 0.0 to 1.0 (from Xiaomi Focus Pen 4096-level digitizer)
  final double tilt;
  final DateTime timestamp;

  const StrokePoint({
    required this.offset,
    this.pressure = 0.5,
    this.tilt = 0.0,
    required this.timestamp,
  });

  StrokePoint copyWith({
    Offset? offset,
    double? pressure,
    double? tilt,
    DateTime? timestamp,
  }) {
    return StrokePoint(
      offset: offset ?? this.offset,
      pressure: pressure ?? this.pressure,
      tilt: tilt ?? this.tilt,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dx': offset.dx,
      'dy': offset.dy,
      'pressure': pressure,
      'tilt': tilt,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory StrokePoint.fromJson(Map<String, dynamic> json) {
    return StrokePoint(
      offset: Offset(
        (json['dx'] as num).toDouble(),
        (json['dy'] as num).toDouble(),
      ),
      pressure: (json['pressure'] as num?)?.toDouble() ?? 0.5,
      tilt: (json['tilt'] as num?)?.toDouble() ?? 0.0,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
