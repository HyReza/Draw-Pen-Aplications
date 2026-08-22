import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/drawing_tool.dart';
import '../../domain/entities/shape_type.dart';
import '../../domain/entities/canvas_background.dart';
import '../state/drawing_controller.dart';
import '../state/overlay_controller.dart';
import 'color_palette_sheet.dart';
import 'shape_selection_sheet.dart';
import 'paper_background_sheet.dart';
import 'stylus_settings_dialog.dart';
import 'text_entry_dialog.dart';

class FloatingToolbar extends StatelessWidget {
  final DrawingController drawingController;
  final OverlayController overlayController;
  final VoidCallback onSaveRequested;
  final VoidCallback onShareRequested;
  final VoidCallback onGalleryRequested;

  const FloatingToolbar({
    super.key,
    required this.drawingController,
    required this.overlayController,
    required this.onSaveRequested,
    required this.onShareRequested,
    required this.onGalleryRequested,
  });

  @override
  Widget build(BuildContext context) {
    final overlayState = overlayController.state;
    final drawingState = drawingController.state;
    final screenSize = MediaQuery.of(context).size;

    return Positioned(
      left: overlayState.toolbarPosition.dx.clamp(10.0, screenSize.width - (overlayState.isToolbarCollapsed ? 70.0 : 640.0)),
      top: overlayState.toolbarPosition.dy.clamp(20.0, screenSize.height - 120.0),
      child: GestureDetector(
        onPanUpdate: (details) {
          overlayController.updateToolbarPosition(
            overlayState.toolbarPosition + details.delta,
          );
        },
        child: overlayState.isToolbarCollapsed
            ? _buildCollapsedFloatingPill(context, drawingState, overlayState)
            : _buildExpandedFloatingToolbar(context, drawingState, overlayState),
      ),
    );
  }

  /// Minimized sleek floating pen pill
  Widget _buildCollapsedFloatingPill(
    BuildContext context,
    dynamic drawingState,
    dynamic overlayState,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.glassBackground,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.glassBorder, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              overlayState.isPassThroughActive ? Icons.visibility : Icons.brush,
              color: overlayState.isPassThroughActive ? Colors.amberAccent : AppColors.primary,
              size: 26,
            ),
            tooltip: 'Buka Toolbar',
            onPressed: () => overlayController.toggleToolbarCollapsed(),
          ),
        ),
      ),
    );
  }

  /// Full-featured glassmorphism floating toolbar
  Widget _buildExpandedFloatingToolbar(
    BuildContext context,
    dynamic drawingState,
    dynamic overlayState,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.glassBackground,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.glassBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              const Icon(Icons.drag_indicator, color: Colors.white24, size: 20),
              const SizedBox(width: 4),

              // Tool: Ballpoint Pen
              _buildToolButton(
                icon: Icons.edit,
                tooltip: 'Pena Halus',
                isActive: drawingState.selectedTool == DrawingToolType.pen,
                onPressed: () => drawingController.setTool(DrawingToolType.pen),
              ),

              // Tool: Highlighter
              _buildToolButton(
                icon: Icons.border_color,
                tooltip: 'Stabilo Transparan',
                isActive: drawingState.selectedTool == DrawingToolType.highlighter,
                onPressed: () => drawingController.setTool(DrawingToolType.highlighter),
              ),

              // Tool: Calligraphy
              _buildToolButton(
                icon: Icons.brush,
                tooltip: 'Kuas Kaligrafi',
                isActive: drawingState.selectedTool == DrawingToolType.calligraphy,
                onPressed: () => drawingController.setTool(DrawingToolType.calligraphy),
              ),

              // Tool: Laser Pointer
              _buildToolButton(
                icon: Icons.flare,
                tooltip: 'Laser Presentasi (Hilang Otomatis)',
                isActive: drawingState.selectedTool == DrawingToolType.laser,
                activeColor: Colors.redAccent,
                onPressed: () => drawingController.setTool(DrawingToolType.laser),
              ),

              // Tool: Neon Pen
              _buildToolButton(
                icon: Icons.wb_incandescent_outlined,
                tooltip: 'Pena Neon Berpendar',
                isActive: drawingState.selectedTool == DrawingToolType.neon,
                activeColor: Colors.cyanAccent,
                onPressed: () => drawingController.setTool(DrawingToolType.neon),
              ),

              // Tool: Eraser
              _buildToolButton(
                icon: Icons.auto_fix_high,
                tooltip: 'Penghapus (Klik 2x ganti mode)',
                isActive: drawingState.selectedTool == DrawingToolType.strokeEraser ||
                    drawingState.selectedTool == DrawingToolType.pixelEraser,
                onPressed: () {
                  if (drawingState.selectedTool == DrawingToolType.strokeEraser) {
                    drawingController.setTool(DrawingToolType.pixelEraser);
                  } else {
                    drawingController.setTool(DrawingToolType.strokeEraser);
                  }
                },
              ),

              // Tool: Shapes
              _buildToolButton(
                icon: Icons.interests_outlined,
                tooltip: 'Bentuk Geometris',
                isActive: drawingState.selectedTool == DrawingToolType.shape,
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ShapeSelectionSheet(
                      selectedShape: drawingState.selectedShapeType,
                      onShapeSelected: (shape) => drawingController.setShapeType(shape),
                    ),
                  );
                },
              ),

              // Tool: Text Annotation
              _buildToolButton(
                icon: Icons.title,
                tooltip: 'Tambah Teks',
                isActive: drawingState.selectedTool == DrawingToolType.text,
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => TextEntryDialog(
                      position: const Offset(100, 200),
                      onTextSubmitted: (anno) => drawingController.addTextAnnotation(anno),
                    ),
                  );
                },
              ),

              const SizedBox(width: 4),
              _buildDivider(),
              const SizedBox(width: 4),

              // Color & Stroke Picker
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ColorPaletteSheet(
                      selectedColor: drawingState.selectedColor,
                      strokeWidth: drawingState.strokeWidth,
                      opacity: drawingState.opacity,
                      onColorSelected: (c) => drawingController.setColor(c),
                      onStrokeWidthChanged: (w) => drawingController.setStrokeWidth(w),
                      onOpacityChanged: (o) => drawingController.setOpacity(o),
                    ),
                  );
                },
                child: Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: drawingState.selectedColor.withOpacity(drawingState.opacity),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: drawingState.selectedColor.withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),

              // Background Selector
              IconButton(
                icon: const Icon(Icons.grid_on, color: Colors.white70, size: 20),
                tooltip: 'Latar Belakang (Whiteboard / Grid / Transparan)',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => PaperBackgroundSheet(
                      currentBackground: drawingState.background,
                      onBackgroundSelected: (bg) => drawingController.setBackground(bg),
                    ),
                  );
                },
              ),

              // Pass-Through Touch (Eye Mode) - Allows interacting with app underneath!
              IconButton(
                icon: Icon(
                  overlayState.isPassThroughActive ? Icons.visibility : Icons.visibility_off_outlined,
                  color: overlayState.isPassThroughActive ? Colors.amberAccent : Colors.white70,
                  size: 22,
                ),
                tooltip: overlayState.isPassThroughActive
                    ? 'Tembus Sentuh Aktif (Bisa klik aplikasi bawah)'
                    : 'Mode Gambar Aktif (Klik untuk tembus sentuh)',
                onPressed: () => overlayController.togglePassThroughMode(),
              ),

              const SizedBox(width: 4),
              _buildDivider(),
              const SizedBox(width: 4),

              // Undo
              IconButton(
                icon: Icon(Icons.undo, color: drawingState.canUndo ? Colors.white : Colors.white24, size: 20),
                tooltip: 'Undo',
                onPressed: drawingState.canUndo ? () => drawingController.undo() : null,
              ),

              // Redo
              IconButton(
                icon: Icon(Icons.redo, color: drawingState.canRedo ? Colors.white : Colors.white24, size: 20),
                tooltip: 'Redo',
                onPressed: drawingState.canRedo ? () => drawingController.redo() : null,
              ),

              // Clear All
              IconButton(
                icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white70, size: 20),
                tooltip: 'Bersihkan Kanvas',
                onPressed: () => _confirmClearCanvas(context),
              ),

              // Save / Export
              IconButton(
                icon: const Icon(Icons.download, color: Colors.greenAccent, size: 22),
                tooltip: 'Simpan ke Galeri / Ekspor',
                onPressed: onSaveRequested,
              ),

              // Stylus Settings
              IconButton(
                icon: const Icon(Icons.tune, color: Colors.white70, size: 20),
                tooltip: 'Pengaturan Focus Pen',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => StylusSettingsDialog(
                      stylusOnlyMode: drawingState.stylusOnlyMode,
                      pressureSensitivityEnabled: drawingState.pressureSensitivityEnabled,
                      autoShapeSnapEnabled: drawingState.autoShapeSnapEnabled,
                      currentPressure: drawingState.currentPressure,
                      onToggleStylusOnly: () => drawingController.toggleStylusOnlyMode(),
                      onTogglePressure: () => drawingController.togglePressureSensitivity(),
                      onToggleAutoShape: () => drawingController.toggleAutoShapeSnap(),
                    ),
                  );
                },
              ),

              // Collapse Button
              IconButton(
                icon: const Icon(Icons.unfold_less, color: Colors.white54, size: 20),
                tooltip: 'Sembunyikan ke Bubble',
                onPressed: () => overlayController.toggleToolbarCollapsed(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String tooltip,
    required bool isActive,
    required VoidCallback onPressed,
    Color? activeColor,
  }) {
    final color = activeColor ?? AppColors.primary;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? color : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: isActive ? color : Colors.white70, size: 21),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 24,
      color: Colors.white12,
    );
  }

  void _confirmClearCanvas(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E22),
        title: const Text('Bersihkan Kanvas?', style: TextStyle(color: Colors.white)),
        content: const Text('Semua coretan yang ada di layar saat ini akan dihapus.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              drawingController.clearCanvas();
              Navigator.pop(ctx);
            },
            child: const Text('Hapus Semua', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
