import 'package:get/get.dart';
import '../providers/api_provider.dart';

class DraftRepository {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  // Get user drafts
  Future<Map<String, dynamic>> getUserDrafts() async {
    try {
      final response = await _apiProvider.get('/drafts');
      return {
        'success': true,
        'data': response.data['data'] ?? [],
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Create new draft
  Future<Map<String, dynamic>> createDraft(Map<String, dynamic> draftData) async {
    try {
      final response = await _apiProvider.post('/drafts', data: draftData);
      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Get specific draft
  Future<Map<String, dynamic>> getDraft(String draftId) async {
    try {
      final response = await _apiProvider.get('/drafts/$draftId');
      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Update draft
  Future<Map<String, dynamic>> updateDraft(String draftId, Map<String, dynamic> draftData) async {
    try {
      final response = await _apiProvider.put('/drafts/$draftId', data: draftData);
      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Delete draft
  Future<Map<String, dynamic>> deleteDraft(String draftId) async {
    try {
      final response = await _apiProvider.delete('/drafts/$draftId');
      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Restore project from draft
  Future<Map<String, dynamic>> restoreFromDraft(String draftId) async {
    try {
      final response = await _apiProvider.post('/drafts/$draftId/restore');
      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }
}
