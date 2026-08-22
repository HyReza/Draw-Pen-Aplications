import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/shape_type.dart';

class ShapeSelectionSheet extends StatelessWidget {
  final ShapeType selectedShape;
  final ValueChanged<ShapeType> onShapeSelected;

  const ShapeSelectionSheet({
    super.key,
    required this.selectedShape,
    required this.onShapeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final shapes = [
      {'type': ShapeType.line, 'label': 'Garis', 'icon': Icons.horizontal_rule},
      {'type': ShapeType.arrow, 'label': 'Panah', 'icon': Icons.arrow_right_alt},
      {'type': ShapeType.doubleArrow, 'label': 'Panah Ganda', 'icon': Icons.swap_horiz},
      {'type': ShapeType.rectangle, 'label': 'Kotak', 'icon': Icons.crop_square},
      {'type': ShapeType.roundedRectangle, 'label': 'Kotak Bulat', 'icon': Icons.rounded_corner},
      {'type': ShapeType.circle, 'label': 'Lingkaran', 'icon': Icons.circle_outlined},
      {'type': ShapeType.triangle, 'label': 'Segitiga', 'icon': Icons.change_history},
      {'type': ShapeType.star, 'label': 'Bintang', 'icon': Icons.star_border},
      {'type': ShapeType.speechBubble, 'label': 'Balon Teks', 'icon': Icons.chat_bubble_outline},
    ];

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
            'Pilih Bentuk Geometris',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: shapes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
            ),
            itemBuilder: (context, index) {
              final item = shapes[index];
              final shapeType = item['type'] as ShapeType;
              final isSelected = selectedShape == shapeType;

              return InkWell(
                onTap: () {
                  onShapeSelected(shapeType);
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.glassActiveButton : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.white12,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        color: isSelected ? AppColors.primary : Colors.white,
                        size: 26,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
