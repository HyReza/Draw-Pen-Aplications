import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ColorPaletteSheet extends StatelessWidget {
  final Color selectedColor;
  final double strokeWidth;
  final double opacity;
  final ValueChanged<Color> onColorSelected;
  final ValueChanged<double> onStrokeWidthChanged;
  final ValueChanged<double> onOpacityChanged;

  const ColorPaletteSheet({
    super.key,
    required this.selectedColor,
    required this.strokeWidth,
    required this.opacity,
    required this.onColorSelected,
    required this.onStrokeWidthChanged,
    required this.onOpacityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E22).withOpacity(0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.glassBorder, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Warna & Ukuran Goresan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),

          // Standard Palette
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: AppColors.standardPalette.map((color) {
              final isSelected = selectedColor.value == color.value;
              return GestureDetector(
                onTap: () => onColorSelected(color),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.white24,
                      width: isSelected ? 3 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.6),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 20, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),
          const Text(
            'Stabilo & Neon Palet',
            style: TextStyle(fontSize: 13, color: Colors.white70),
          ),
          const SizedBox(height: 8),

          // Neon / Highlighter Palette
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: AppColors.neonPalette.map((color) {
              final isSelected = selectedColor.value == color.value;
              return GestureDetector(
                onTap: () => onColorSelected(color),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          // Stroke Thickness Slider with dynamic preview
          Row(
            children: [
              const Text('Ukuran: ', style: TextStyle(color: Colors.white70)),
              Text('${strokeWidth.toStringAsFixed(1)} px', style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                width: strokeWidth.clamp(4.0, 36.0),
                height: strokeWidth.clamp(4.0, 36.0),
                decoration: BoxDecoration(
                  color: selectedColor.withOpacity(opacity),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          Slider(
            value: strokeWidth,
            min: 1.0,
            max: 50.0,
            onChanged: onStrokeWidthChanged,
          ),

          // Opacity Slider
          Row(
            children: [
              const Text('Transparansi: ', style: TextStyle(color: Colors.white70)),
              Text('${(opacity * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: opacity,
            min: 0.1,
            max: 1.0,
            onChanged: onOpacityChanged,
          ),
        ],
      ),
    );
  }
}
