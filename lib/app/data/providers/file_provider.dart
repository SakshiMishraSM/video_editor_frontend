import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:get/get.dart';

class FileProvider extends GetxService {
  late Directory _documentsDirectory;
  late Directory _temporaryDirectory;
  late Directory _applicationDirectory;

  Future<FileProvider> init() async {
    _documentsDirectory = await getApplicationDocumentsDirectory();
    _temporaryDirectory = await getTemporaryDirectory();
    _applicationDirectory = await getApplicationSupportDirectory();
    
    // Create necessary directories
    await _createDirectories();
    
    return this;
  }

  Future<void> _createDirectories() async {
    final directories = [
      '${_documentsDirectory.path}/projects',
      '${_documentsDirectory.path}/drafts',
      '${_documentsDirectory.path}/exports',
      '${_temporaryDirectory.path}/processing',
      '${_temporaryDirectory.path}/cache',
    ];

    for (final dir in directories) {
      final directory = Directory(dir);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
    }
  }

  // Directory getters
  Directory get documentsDirectory => _documentsDirectory;
  Directory get temporaryDirectory => _temporaryDirectory;
  Directory get applicationDirectory => _applicationDirectory;

  // Specific directories
  String get projectsPath => '${_documentsDirectory.path}/projects';
  String get draftsPath => '${_documentsDirectory.path}/drafts';
  String get exportsPath => '${_documentsDirectory.path}/exports';
  String get cachePath => '${_temporaryDirectory.path}/cache';
  String get processingPath => '${_temporaryDirectory.path}/processing';

  // File operations
  Future<File> createFile(String path, String content) async {
    final file = File(path);
    await file.create(recursive: true);
    return await file.writeAsString(content);
  }

  Future<String> readFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      return await file.readAsString();
    }
    throw FileSystemException('File not found: $path');
  }

  Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<bool> fileExists(String path) async {
    final file = File(path);
    return await file.exists();
  }

  Future<int> getFileSize(String path) async {
    final file = File(path);
    if (await file.exists()) {
      return await file.length();
    }
    return 0;
  }

  Future<DateTime> getFileModifiedDate(String path) async {
    final file = File(path);
    if (await file.exists()) {
      final stat = await file.stat();
      return stat.modified;
    }
    return DateTime.now();
  }

  // Directory operations
  Future<List<FileSystemEntity>> listDirectory(String path) async {
    final directory = Directory(path);
    if (await directory.exists()) {
      return await directory.list().toList();
    }
    return [];
  }

  Future<void> createDirectory(String path) async {
    final directory = Directory(path);
    await directory.create(recursive: true);
  }

  Future<void> deleteDirectory(String path) async {
    final directory = Directory(path);
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  // Cache management
  Future<void> clearCache() async {
    final cacheDir = Directory(cachePath);
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
      await cacheDir.create();
    }
  }

  Future<void> clearProcessingFiles() async {
    final processingDir = Directory(processingPath);
    if (await processingDir.exists()) {
      await processingDir.delete(recursive: true);
      await processingDir.create();
    }
  }

  // File utilities
  String generateUniqueFileName(String baseName, String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${baseName}_$timestamp.$extension';
  }

  String getFileExtension(String path) {
    return path.split('.').last.toLowerCase();
  }

  String getFileName(String path) {
    return path.split('/').last;
  }

  String getFileNameWithoutExtension(String path) {
    final fileName = getFileName(path);
    final lastDot = fileName.lastIndexOf('.');
    return lastDot > 0 ? fileName.substring(0, lastDot) : fileName;
  }
}
