import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/drawing_document.dart';

abstract class ILocalStorageDataSource {
  Future<List<DrawingDocument>> getAllDocuments();
  Future<DrawingDocument?> getDocumentById(String id);
  Future<void> saveDocument(DrawingDocument document);
  Future<void> deleteDocument(String id);
  Future<void> clearAll();
}

class LocalStorageDataSource implements ILocalStorageDataSource {
  final SharedPreferences sharedPreferences;

  LocalStorageDataSource({required this.sharedPreferences});

  @override
  Future<List<DrawingDocument>> getAllDocuments() async {
    try {
      final jsonList = sharedPreferences.getStringList(AppConstants.keyPrefSavedDrawings) ?? [];
      final List<DrawingDocument> docs = [];
      for (final jsonStr in jsonList) {
        try {
          final map = jsonDecode(jsonStr) as Map<String, dynamic>;
          docs.add(DrawingDocument.fromJson(map));
        } catch (_) {}
      }
      // Sort newest first
      docs.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return docs;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<DrawingDocument?> getDocumentById(String id) async {
    final docs = await getAllDocuments();
    try {
      return docs.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveDocument(DrawingDocument document) async {
    final docs = await getAllDocuments();
    final index = docs.indexWhere((d) => d.id == document.id);
    if (index >= 0) {
      docs[index] = document;
    } else {
      docs.insert(0, document);
    }

    final jsonList = docs.map((d) => jsonEncode(d.toJson())).toList();
    await sharedPreferences.setStringList(AppConstants.keyPrefSavedDrawings, jsonList);
  }

  @override
  Future<void> deleteDocument(String id) async {
    final docs = await getAllDocuments();
    docs.removeWhere((d) => d.id == id);
    final jsonList = docs.map((d) => jsonEncode(d.toJson())).toList();
    await sharedPreferences.setStringList(AppConstants.keyPrefSavedDrawings, jsonList);
  }

  @override
  Future<void> clearAll() async {
    await sharedPreferences.remove(AppConstants.keyPrefSavedDrawings);
  }
}
