import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../core/platform/platform_channel_interface.dart';
import '../../domain/entities/drawing_document.dart';

abstract class IExportDataSource {
  Future<String?> exportToGallery(Uint8List imageBytes, {String? fileName});
  Future<String?> exportToPdf(DrawingDocument document, Uint8List imageBytes);
  Future<bool> copyToClipboard(Uint8List imageBytes);
  Future<void> shareDrawing(Uint8List imageBytes, {String? text});
}

class ExportDataSource implements IExportDataSource {
  final IPlatformChannelService platformService;

  ExportDataSource({required this.platformService});

  @override
  Future<String?> exportToGallery(Uint8List imageBytes, {String? fileName}) async {
    return await platformService.saveImageToGallery(imageBytes, fileName: fileName);
  }

  @override
  Future<String?> exportToPdf(DrawingDocument document, Uint8List imageBytes) async {
    try {
      final pdf = pw.Document();
      final image = pw.MemoryImage(imageBytes);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.FullPage(
              ignoreMargins: true,
              child: pw.Center(
                child: pw.Image(image, fit: pw.BoxFit.contain),
              ),
            );
          },
        ),
      );

      final tempDir = await getTemporaryDirectory();
      final fileName = 'FocusDraw_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());
      return file.path;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> copyToClipboard(Uint8List imageBytes) async {
    return await platformService.copyImageToClipboard(imageBytes);
  }

  @override
  Future<void> shareDrawing(Uint8List imageBytes, {String? text}) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/FocusDraw_Share_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(imageBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: text ?? 'Dibuat dengan FocusDraw Pro di Xiaomi Pad 8 Pro',
      );
    } catch (e) {
      // Fallback
    }
  }
}
