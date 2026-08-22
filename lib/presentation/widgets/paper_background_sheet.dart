import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/canvas_background.dart';

class PaperBackgroundSheet extends StatelessWidget {
  final CanvasBackground currentBackground;
  final ValueChanged<CanvasBackground> onBackgroundSelected;

  const PaperBackgroundSheet({
    super.key,
    required this.currentBackground,
    required this.onBackgroundSelected,
  });

  @override
  Widget build(BuildContext context) {
    final backgrounds = [
      {'type': BackgroundType.transparent, 'title': 'Layar Transparan', 'subtitle': 'Overlay di atas aplikasi HP/Tab', 'icon': Icons.layers_clear},
      {'type': BackgroundType.whiteboard, 'title': 'Papan Putih', 'subtitle': 'Kertas putih bersih', 'icon': Icons.crop_portrait},
      {'type': BackgroundType.blackboard, 'title': 'Papan Hitam OLED', 'subtitle': 'Gelap hemat daya & nyaman di mata', 'icon': Icons.dark_mode},
      {'type': BackgroundType.grid, 'title': 'Kertas Kotak-kotak', 'subtitle': 'Grid matematika & diagram', 'icon': Icons.grid_4x4},
      {'type': BackgroundType.dotGrid, 'title': 'Kertas Titik-titik', 'subtitle': 'Bullet journaling & sketsa', 'icon': Icons.grain},
      {'type': BackgroundType.ruled, 'title': 'Kertas Garis Buku', 'subtitle': 'Garis catatan rapi', 'icon': Icons.format_align_justify},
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
            'Pilih Latar Belakang Kanvas',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 14),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: backgrounds.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final bg = backgrounds[index];
              final bgType = bg['type'] as BackgroundType;
              final isSelected = currentBackground.type == bgType;

              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : Colors.white10,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                tileColor: isSelected ? AppColors.glassActiveButton : Colors.white.withOpacity(0.04),
                leading: Icon(bg['icon'] as IconData, color: isSelected ? AppColors.primary : Colors.white70),
                title: Text(bg['title'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(bg['subtitle'] as String, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                onTap: () {
                  onBackgroundSelected(currentBackground.copyWith(type: bgType));
                  Navigator.pop(context);
                },
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
