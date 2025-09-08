import 'package:get/get.dart';
import '../providers/api_provider.dart';
import '../models/video_project_model.dart';

class VideoRepository {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  Future<Map<String, dynamic>> getProjects() async {
    try {
      final response = await _apiProvider.get('/videos');
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getProjectById(String id) async {
    try {
      final response = await _apiProvider.get('/videos/$id');
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> createProject(Map<String, dynamic> projectData) async {
    try {
      final response = await _apiProvider.post('/videos', data: projectData);
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateProject(String id, Map<String, dynamic> projectData) async {
    try {
      final response = await _apiProvider.put('/videos/$id', data: projectData);
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> deleteProject(String id) async {
    try {
      final response = await _apiProvider.delete('/videos/$id');
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> addLayer(String projectId, Map<String, dynamic> layerData) async {
    try {
      final response = await _apiProvider.post('/videos/$projectId/layers', data: layerData);
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateLayer(String projectId, String layerId, Map<String, dynamic> layerData) async {
    try {
      final response = await _apiProvider.put('/videos/$projectId/layers/$layerId', data: layerData);
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> deleteLayer(String projectId, String layerId) async {
    try {
      final response = await _apiProvider.delete('/videos/$projectId/layers/$layerId');
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> exportProject(String projectId, Map<String, dynamic> exportSettings) async {
    try {
      final response = await _apiProvider.post('/videos/$projectId/export', data: exportSettings);
      return {
        'success': true,
        'data': response.data,
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }
}
