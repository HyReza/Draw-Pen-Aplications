import 'dart:typed_data';
import '../entities/drawing_document.dart';

abstract class IExportRepository {
  Future<String?> exportToGallery(Uint8List imageBytes, {String? fileName});
  Future<String?> exportToPdf(DrawingDocument document, Uint8List imageBytes);
  Future<bool> copyToClipboard(Uint8List imageBytes);
  Future<void> shareDrawing(Uint8List imageBytes, {String? text});
}
