import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StylusSettingsDialog extends StatelessWidget {
  final bool stylusOnlyMode;
  final bool pressureSensitivityEnabled;
  final bool autoShapeSnapEnabled;
  final double currentPressure;
  final VoidCallback onToggleStylusOnly;
  final VoidCallback onTogglePressure;
  final VoidCallback onToggleAutoShape;

  const StylusSettingsDialog({
    super.key,
    required this.stylusOnlyMode,
    required this.pressureSensitivityEnabled,
    required this.autoShapeSnapEnabled,
    required this.currentPressure,
    required this.onToggleStylusOnly,
    required this.onTogglePressure,
    required this.onToggleAutoShape,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E22),
      title: const Row(
        children: [
          Icon(Icons.edit_outlined, color: AppColors.primary),
          SizedBox(width: 10),
          Text('Pengaturan Xiaomi Focus Pen', style: TextStyle(fontSize: 17, color: Colors.white)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Optimasi Stylus & Palm Rejection',
              style: TextStyle(fontSize: 13, color: Colors.white60),
            ),
            const SizedBox(height: 12),

            // Stylus Only Mode
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mode Hanya Stylus (Palm Rejection)', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Mengabaikan sentuhan jari/telapak tangan agar tidak mencoret secara tidak sengaja', style: TextStyle(fontSize: 12, color: Colors.white54)),
              value: stylusOnlyMode,
              activeColor: AppColors.primary,
              onChanged: (_) => onToggleStylusOnly(),
            ),
            const Divider(color: Colors.white12),

            // Pressure Sensitivity
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sensitivitas Tekanan (Pressure)', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Ketebalan garis dinamis mengikuti kekuatan tekan stylus Focus Pen', style: TextStyle(fontSize: 12, color: Colors.white54)),
              value: pressureSensitivityEnabled,
              activeColor: AppColors.primary,
              onChanged: (_) => onTogglePressure(),
            ),
            const Divider(color: Colors.white12),

            // Auto Shape Snap
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Auto-Snap Bentuk Geometris', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Tahan stylus diam 0.5 detik di akhir garis untuk merapikan otomatis menjadi lingkaran/kotak/garis lurus', style: TextStyle(fontSize: 12, color: Colors.white54)),
              value: autoShapeSnapEnabled,
              activeColor: AppColors.primary,
              onChanged: (_) => onToggleAutoShape(),
            ),
            const Divider(color: Colors.white12),

            // Live Pressure Level Monitor
            const SizedBox(height: 8),
            const Text('Indikator Tekanan Stylus Real-time:', style: TextStyle(fontSize: 12, color: Colors.white70)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: currentPressure,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 4),
            Text(
              'Tingkat Tekanan: ${(currentPressure * 100).toInt()}%',
              style: const TextStyle(fontSize: 11, color: Colors.white38),
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
