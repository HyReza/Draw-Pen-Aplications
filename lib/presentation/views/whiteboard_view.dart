import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/platform/platform_channel_interface.dart';
import '../../domain/entities/canvas_background.dart';
import '../../domain/entities/drawing_document.dart';
import '../../domain/repositories/drawing_repository.dart';
import '../../domain/repositories/export_repository.dart';
import '../painters/canvas_painter.dart';
import '../painters/laser_trail_painter.dart';
import '../painters/background_grid_painter.dart';
import '../state/drawing_controller.dart';
import '../state/overlay_controller.dart';
import '../widgets/floating_toolbar.dart';
import 'gallery_view.dart';

class WhiteboardView extends StatefulWidget {
  final IPlatformChannelService platformService;
  final IDrawingRepository drawingRepository;
  final IExportRepository exportRepository;
  final CanvasBackground initialBackground;
  final DrawingDocument? initialDocument;

  const WhiteboardView({
    super.key,
    required this.platformService,
    required this.drawingRepository,
    required this.exportRepository,
    this.initialBackground = const CanvasBackground(type: BackgroundType.whiteboard),
    this.initialDocument,
  });

  @override
  State<WhiteboardView> createState() => _WhiteboardViewState();
}

class _WhiteboardViewState extends State<WhiteboardView> {
  late final DrawingController _drawingController;
  late final OverlayController _overlayController;
  final GlobalKey _canvasBoundaryKey = GlobalKey();
  String _documentTitle = 'Catatan Tanpa Judul';

  @override
  void initState() {
    super.initState();
    _drawingController = DrawingController();
    _overlayController = OverlayController(platformService: widget.platformService);

    if (widget.initialDocument != null) {
      _documentTitle = widget.initialDocument!.title;
      _drawingController.setBackground(widget.initialDocument!.background);
    } else {
      _drawingController.setBackground(widget.initialBackground);
    }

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
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Future<void> _handleSave() async {
    final bytes = await _captureCanvasBytes();
    if (bytes == null) return;

    final doc = DrawingDocument(
      id: widget.initialDocument?.id,
      title: _documentTitle,
      strokes: _drawingController.state.strokes,
      shapes: _drawingController.state.shapes,
      textAnnotations: _drawingController.state.textAnnotations,
      background: _drawingController.state.background,
      thumbnailBytes: bytes,
    );

    await widget.drawingRepository.saveDocument(doc);
    await widget.exportRepository.exportToGallery(bytes, fileName: '$_documentTitle.png');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ "$_documentTitle" tersimpan di Galeri & Buku Catatan'),
          backgroundColor: const Color(0xFF1E1E22),
        ),
      );
    }
  }

  Future<void> _handleShare() async {
    final bytes = await _captureCanvasBytes();
    if (bytes != null) {
      await widget.exportRepository.shareDrawing(bytes, text: _documentTitle);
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
      backgroundColor: drawingState.background.type == BackgroundType.blackboard
          ? const Color(0xFF121214)
          : Colors.white,
      appBar: AppBar(
        title: InkWell(
          onTap: _renameDocumentDialog,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _documentTitle,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.edit_outlined, size: 16, color: Colors.white60),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open_outlined),
            tooltip: 'Buka Buku Catatan',
            onPressed: _openGallery,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Ekspor Dokumen PDF',
            onPressed: _exportPdf,
          ),
        ],
      ),
      body: Stack(
        children: [
          RepaintBoundary(
            key: _canvasBoundaryKey,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _drawingController.onPointerDown,
              onPointerMove: _drawingController.onPointerMove,
              onPointerUp: _drawingController.onPointerUp,
              onPointerCancel: _drawingController.onPointerCancel,
              onPointerHover: _drawingController.onPointerHover,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: BackgroundGridPainter(background: drawingState.background),
                    size: Size.infinite,
                  ),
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
                  CustomPaint(
                    painter: LaserTrailPainter(laserStrokes: drawingState.laserStrokes),
                    size: Size.infinite,
                  ),
                ],
              ),
            ),
          ),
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

  void _renameDocumentDialog() {
    final controller = TextEditingController(text: _documentTitle);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E22),
        title: const Text('Ubah Judul Catatan', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Nama catatan...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                setState(() => _documentTitle = controller.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf() async {
    final bytes = await _captureCanvasBytes();
    if (bytes == null) return;

    final doc = DrawingDocument(
      title: _documentTitle,
      strokes: _drawingController.state.strokes,
      background: _drawingController.state.background,
    );

    final path = await widget.exportRepository.exportToPdf(doc, bytes);
    if (mounted && path != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('📄 PDF berhasil dibuat: $path'),
          backgroundColor: const Color(0xFF1E1E22),
        ),
      );
    }
  }
}
