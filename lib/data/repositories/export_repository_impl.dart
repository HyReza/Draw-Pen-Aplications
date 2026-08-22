import 'dart:typed_data';
import '../../domain/entities/drawing_document.dart';
import '../../domain/repositories/export_repository.dart';
import '../datasources/export_datasource.dart';

class ExportRepositoryImpl implements IExportRepository {
  final IExportDataSource exportDataSource;

  ExportRepositoryImpl({required this.exportDataSource});

  @override
  Future<String?> exportToGallery(Uint8List imageBytes, {String? fileName}) async {
    return await exportDataSource.exportToGallery(imageBytes, fileName: fileName);
  }

  @override
  Future<String?> exportToPdf(DrawingDocument document, Uint8List imageBytes) async {
    return await exportDataSource.exportToPdf(document, imageBytes);
  }

  @override
  Future<bool> copyToClipboard(Uint8List imageBytes) async {
    return await exportDataSource.copyToClipboard(imageBytes);
  }

  @override
  Future<void> shareDrawing(Uint8List imageBytes, {String? text}) async {
    await exportDataSource.shareDrawing(imageBytes, text: text);
  }
}
