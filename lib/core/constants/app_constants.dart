class AppConstants {
  AppConstants._();

  // App Metadata
  static const String appName = 'FocusDraw Pro';
  static const String appTagline = 'Xiaomi Pad Screen Annotator & Pen Studio';

  // Drawing Defaults
  static const double defaultStrokeWidth = 4.0;
  static const double minStrokeWidth = 1.0;
  static const double maxStrokeWidth = 50.0;
  static const double defaultHighlighterWidth = 24.0;
  static const double defaultEraserRadius = 20.0;
  static const double defaultCalligraphyWidth = 6.0;

  // Pressure Dynamics
  static const double minPressureMultiplier = 0.3;
  static const double maxPressureMultiplier = 2.0;

  // Laser Trail
  static const Duration laserDuration = Duration(milliseconds: 1500);

  // Shape Recognition
  static const Duration shapeHoldThreshold = Duration(milliseconds: 450);

  // Storage Keys
  static const String keyPrefSavedDrawings = 'focusdraw_saved_documents';
  static const String keyPrefStylusOnlyMode = 'focusdraw_stylus_only_mode';
  static const String keyPrefPressureEnabled = 'focusdraw_pressure_enabled';
  static const String keyPrefAutoShapeSnap = 'focusdraw_auto_shape_snap';
  static const String keyPrefQuickColor = 'focusdraw_quick_color';
  static const String keyPrefLastTool = 'focusdraw_last_tool';
}
