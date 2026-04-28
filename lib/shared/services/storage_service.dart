import 'dart:io';
import 'package:amplify_flutter/amplify_flutter.dart';
import '../errors/app_exception.dart' as app;

class StorageService {
  // ── Upload ─────────────────────────────────────────────
  Future<String> uploadFile(File file, String key) async {
    try {
      final result = await Amplify.Storage.uploadFile(
        localFile: AWSFile.fromPath(file.path),
        // Use StoragePath.fromString for v2
        path: StoragePath.fromString('public/$key'), 
      ).result;
      
      return result.uploadedItem.path;
    } on StorageException catch (e) {
      throw app.AppException('Upload Failed: ${e.message}');
    }
  }

  // ── Get URL ────────────────────────────────────────────
  Future<String> getDownloadUrl(String key) async {
    try {
      final result = await Amplify.Storage.getUrl(
        path: StoragePath.fromString('public/$key'),
      ).result;
      return result.url.toString();
    } on StorageException catch (e) {
      throw app.AppException('URL Fetch Failed: ${e.message}');
    }
  }

  // ── Delete ─────────────────────────────────────────────
  Future<void> deleteFile(String key) async {
    try {
      await Amplify.Storage.remove(
        path: StoragePath.fromString('public/$key'),
      ).result;
    } on StorageException catch (e) {
      throw app.AppException('Delete Failed: ${e.message}');
    }
  }
}