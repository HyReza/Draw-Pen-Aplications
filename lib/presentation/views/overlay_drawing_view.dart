import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/platform/platform_channel_interface.dart';
import '../../domain/repositories/drawing_repository.dart';
import '../../domain/repositories/export_repository.dart';
import '../../domain/entities/drawing_document.dart';
import '../painters/canvas_painter.dart';
import '../painters/laser_trail_painter.dart';
import '../painters/background_grid_painter.dart';
import '../state/drawing_controller.dart';
import '../state/overlay_controller.dart';
import '../widgets/floating_toolbar.dart';
import 'gallery_view.dart';

class OverlayDrawingView extends StatefulWidget {
  final IPlatformChannelService platformService;
  final IDrawingRepository drawingRepository;
  final IExportRepository exportRepository;

  const OverlayDrawingView({
    super.key,
    required this.platformService,
    required this.drawingRepository,
    required this.exportRepository,
  });

  @override
  State<OverlayDrawingView> createState() => _OverlayDrawingViewState();
}

class _OverlayDrawingViewState extends State<OverlayDrawingView> {
  late final DrawingController _drawingController;
  late final OverlayController _overlayController;
  final GlobalKey _canvasBoundaryKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _drawingController = DrawingController();
    _overlayController = OverlayController(platformService: widget.platformService);

    // Register Xiaomi Focus Pen stylus button callback
    widget.platformService.setOnStylusButtonCallback((button, isDown) {
      _drawingController.onStylusButtonTrigger(button, isDown);
    });

    _drawingController.addListener(() => setState(() {}));
    _overlayController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _drawingController.dispose();
    _overlayController.dispose();
    super.dispose();
  }

  Future<Uint8List?> _captureCanvasBytes() async {
    try {
      final boundary = _canvasBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 2.5); // High-res tablet export
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Future<void> _handleSave() async {
    final bytes = await _captureCanvasBytes();
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengambil gambar kanvas')),
      );
      return;
    }

    // Save to native Android Gallery
    final savedPath = await widget.exportRepository.exportToGallery(bytes);

    // Also auto-save to app internal notebook document
    final doc = DrawingDocument(
      title: 'Coret Layar ${DateTime.now().hour}:${DateTime.now().minute}',
      strokes: _drawingController.state.strokes,
      shapes: _drawingController.state.shapes,
      textAnnotations: _drawingController.state.textAnnotations,
      background: _drawingController.state.background,
      thumbnailBytes: bytes,
    );
    await widget.drawingRepository.saveDocument(doc);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(savedPath != null
              ? '✅ Berhasil disimpan ke Galeri Tablet & Catatan'
              : '✅ Catatan berhasil disimpan'),
          backgroundColor: const Color(0xFF1E1E22),
          action: SnackBarAction(
            label: 'Lihat Galeri',
            textColor: Colors.greenAccent,
            onPressed: _openGallery,
          ),
        ),
      );
    }
  }

  Future<void> _handleShare() async {
    final bytes = await _captureCanvasBytes();
    if (bytes != null) {
      await widget.exportRepository.shareDrawing(bytes);
    }
  }

  void _openGallery() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GalleryView(
          drawingRepository: widget.drawingRepository,
          exportRepository: widget.exportRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final drawingState = _drawingController.state;
    final overlayState = _overlayController.state;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // 1. Drawing Canvas (RepaintBoundary for high-res export)
          RepaintBoundary(
            key: _canvasBoundaryKey,
            child: Listener(
              behavior: overlayState.isPassThroughActive
                  ? HitTestBehavior.translucent
                  : HitTestBehavior.opaque,
              onPointerDown: overlayState.isPassThroughActive
                  ? null
                  : _drawingController.onPointerDown,
              onPointerMove: overlayState.isPassThroughActive
                  ? null
                  : _drawingController.onPointerMove,
              onPointerUp: overlayState.isPassThroughActive
                  ? null
                  : _drawingController.onPointerUp,
              onPointerCancel: overlayState.isPassThroughActive
                  ? null
                  : _drawingController.onPointerCancel,
              onPointerHover: overlayState.isPassThroughActive
                  ? null
                  : _drawingController.onPointerHover,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background Grid/Paper Painter
                  CustomPaint(
                    painter: BackgroundGridPainter(background: drawingState.background),
                    size: Size.infinite,
                  ),

                  // Main Hardware-Accelerated Drawing Canvas
                  CustomPaint(
                    painter: CanvasPainter(
                      strokes: drawingState.strokes,
                      currentStroke: drawingState.currentStroke,
                      shapes: drawingState.shapes,
                      textAnnotations: drawingState.textAnnotations,
                      stylusHoverPosition: drawingState.activeStylusHoverPosition,
                      currentPressure: drawingState.currentPressure,
                      activeTool: drawingState.selectedTool,
                      activeColor: drawingState.selectedColor,
                    ),
                    size: Size.infinite,
                  ),

                  // Real-time Fading Laser Trail
                  CustomPaint(
                    painter: LaserTrailPainter(laserStrokes: drawingState.laserStrokes),
                    size: Size.infinite,
                  ),
                ],
              ),
            ),
          ),

          // 2. Pass-Through Active Banner (Notification banner when Click-Through is enabled)
          if (overlayState.isPassThroughActive)
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility, color: Colors.black87, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Mode Tembus Sentuh Aktif (Bisa klik & scroll aplikasi bawah)',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 3. Floating Draggable Glassmorphic Toolbar
          FloatingToolbar(
            drawingController: _drawingController,
            overlayController: _overlayController,
            onSaveRequested: _handleSave,
            onShareRequested: _handleShare,
            onGalleryRequested: _openGallery,
          ),
        ],
      ),
    );
  }
}
