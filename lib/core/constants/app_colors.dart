import 'package:flutter/material.dart';

/// App-wide design color palette inspired by HyperOS, sleek dark aesthetics,
/// vibrant neon accents, and natural stationery tones.
class AppColors {
  AppColors._();

  // Brand Accents
  static const Color primary = Color(0xFF007AFF); // Xiaomi / iOS dynamic blue
  static const Color primaryDark = Color(0xFF0A84FF);
  static const Color accent = Color(0xFFFF5252);
  static const Color highlight = Color(0xFFFFD600);

  // Glassmorphism Dark UI
  static const Color glassBackground = Color(0xCC1C1C1E);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color glassActiveButton = Color(0x33007AFF);
  static const Color surfaceDark = Color(0xFF121212);
  static const Color cardDark = Color(0xFF1E1E1E);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0A0A0);

  // Default Quick Drawing Palettes
  static const List<Color> standardPalette = [
    Color(0xFF000000), // Black
    Color(0xFFFFFFFF), // White
    Color(0xFFFF3B30), // Bright Red
    Color(0xFFFF9500), // Orange
    Color(0xFFFFCC00), // Yellow
    Color(0xFF34C759), // Green
    Color(0xFF007AFF), // Blue
    Color(0xFF5856D6), // Purple
    Color(0xFFAF52DE), // Violet
    Color(0xFFFF2D55), // Pink
    Color(0xFF8E8E93), // Gray
    Color(0xFF5AC8FA), // Cyan
  ];

  // Highlighter Tints (Soft translucent colors)
  static const List<Color> highlighterPalette = [
    Color(0x80FFEB3B), // Translucent Yellow
    Color(0x8069F0AE), // Translucent Mint Green
    Color(0x8040C4FF), // Translucent Sky Blue
    Color(0x80FF80AB), // Translucent Pink
    Color(0x80FFD180), // Translucent Orange
    Color(0x80E040FB), // Translucent Purple
  ];

  // Neon / Laser Glow Colors
  static const List<Color> neonPalette = [
    Color(0xFFFF0055), // Neon Red/Pink
    Color(0xFF00E5FF), // Neon Cyan
    Color(0xFF00E676), // Neon Green
    Color(0xFFFFEA00), // Neon Yellow
    Color(0xFFD500F9), // Neon Magenta
    Color(0xFFFF6D00), // Neon Amber
  ];
}
