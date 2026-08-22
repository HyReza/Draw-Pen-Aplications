import '../entities/drawing_document.dart';

abstract class IDrawingRepository {
  Future<List<DrawingDocument>> getAllDocuments();
  Future<DrawingDocument?> getDocumentById(String id);
  Future<void> saveDocument(DrawingDocument document);
  Future<void> deleteDocument(String id);
  Future<void> clearAllDocuments();
}
