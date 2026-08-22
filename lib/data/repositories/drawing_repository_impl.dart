import '../../domain/entities/drawing_document.dart';
import '../../domain/repositories/drawing_repository.dart';
import '../datasources/local_storage_datasource.dart';

class DrawingRepositoryImpl implements IDrawingRepository {
  final ILocalStorageDataSource localDataSource;

  DrawingRepositoryImpl({required this.localDataSource});

  @override
  Future<List<DrawingDocument>> getAllDocuments() async {
    return await localDataSource.getAllDocuments();
  }

  @override
  Future<DrawingDocument?> getDocumentById(String id) async {
    return await localDataSource.getDocumentById(id);
  }

  @override
  Future<void> saveDocument(DrawingDocument document) async {
    await localDataSource.saveDocument(document);
  }

  @override
  Future<void> deleteDocument(String id) async {
    await localDataSource.deleteDocument(id);
  }

  @override
  Future<void> clearAllDocuments() async {
    await localDataSource.clearAll();
  }
}
