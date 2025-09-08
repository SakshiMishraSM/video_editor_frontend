import 'package:get/get.dart';
import '../providers/api_provider.dart';

class TemplateRepository {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  Future<Map<String, dynamic>> getAllTemplates() async {
    try {
      final response = await _apiProvider.get('/templates');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> getTemplate(String templateId) async {
    try {
      final response = await _apiProvider.get('/templates/$templateId');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> createTemplate(Map<String, dynamic> data) async {
    try {
      final response = await _apiProvider.post('/templates', data: data);
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> updateTemplate(String templateId, Map<String, dynamic> data) async {
    try {
      final response = await _apiProvider.put('/templates/$templateId', data: data);
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteTemplate(String templateId) async {
    try {
      final response = await _apiProvider.delete('/templates/$templateId');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> getCategories() async {
    try {
      final response = await _apiProvider.get('/templates/categories');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }
}
