import 'package:get/get.dart';
import 'dart:convert';
import '../data/providers/file_provider.dart';

class DraftService extends GetxService {
  final FileProvider _fileProvider = Get.find<FileProvider>();

  Future<DraftService> init() async {
    return this;
  }

  Future<List<Map<String, dynamic>>> fetchDrafts() async {
    try {
      final draftsPath = _fileProvider.draftsPath;
      final draftFiles = await _fileProvider.listDirectory(draftsPath);
      
      List<Map<String, dynamic>> drafts = [];
      for (var file in draftFiles) {
        if (file.path.endsWith('.json')) {
          final content = await _fileProvider.readFile(file.path);
          final draftData = jsonDecode(content);
          drafts.add(draftData);
        }
      }
      
      return drafts;
    } catch (error) {
      print('Error fetching drafts: $error');
      return [];
    }
  }

  Future<bool> saveDraft(Map<String, dynamic> draftData) async {
    try {
      final draftId = draftData['id'] ?? DateTime.now().millisecondsSinceEpoch.toString();
      final fileName = 'draft_$draftId.json';
      final filePath = '${_fileProvider.draftsPath}/$fileName';
      
      draftData['id'] = draftId;
      draftData['updatedAt'] = DateTime.now().toIso8601String();
      
      final content = jsonEncode(draftData);
      await _fileProvider.createFile(filePath, content);
      
      return true;
    } catch (error) {
      print('Error saving draft: $error');
      return false;
    }
  }

  Future<bool> deleteDraft(String draftId) async {
    try {
      final fileName = 'draft_$draftId.json';
      final filePath = '${_fileProvider.draftsPath}/$fileName';
      
      await _fileProvider.deleteFile(filePath);
      return true;
    } catch (error) {
      print('Error deleting draft: $error');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getDraftById(String draftId) async {
    try {
      final fileName = 'draft_$draftId.json';
      final filePath = '${_fileProvider.draftsPath}/$fileName';
      
      if (await _fileProvider.fileExists(filePath)) {
        final content = await _fileProvider.readFile(filePath);
        return jsonDecode(content);
      }
      
      return null;
    } catch (error) {
      print('Error getting draft: $error');
      return null;
    }
  }

  Future<void> cleanupOldDrafts({int maxDaysOld = 30}) async {
    try {
      final drafts = await fetchDrafts();
      final cutoffDate = DateTime.now().subtract(Duration(days: maxDaysOld));
      
      for (var draft in drafts) {
        final updatedAt = DateTime.parse(draft['updatedAt']);
        if (updatedAt.isBefore(cutoffDate)) {
          await deleteDraft(draft['id']);
        }
      }
    } catch (error) {
      print('Error cleaning up drafts: $error');
    }
  }
}
