import 'package:get/get.dart';
import '../providers/api_provider.dart';

class MediaRepository {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  Future<Map<String, dynamic>> uploadFile(String filePath, String mediaType, {Function(double)? onProgress}) async {
    try {
      final response = await _apiProvider.uploadFile(
        '/media/upload',
        filePath,
        fieldName: 'media',
        data: {'type': mediaType},
        onProgress: onProgress,
      );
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

  Future<Map<String, dynamic>> uploadMultipleFiles(List<String> filePaths, {Function(double)? onProgress}) async {
    try {
      final response = await _apiProvider.uploadMultipleFiles(
        '/media/upload-multiple',
        filePaths,
        onProgress: onProgress,
      );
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

  Future<Map<String, dynamic>> getMediaLibrary() async {
    try {
      final response = await _apiProvider.get('/media/library');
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

  Future<Map<String, dynamic>> deleteMedia(String mediaId) async {
    try {
      final response = await _apiProvider.delete('/media/$mediaId');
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

  Future<Map<String, dynamic>> generateThumbnail(String videoUrl) async {
    try {
      final response = await _apiProvider.post('/media/thumbnail', data: {'videoUrl': videoUrl});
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

  Future<Map<String, dynamic>> trimAudio(String audioUrl, double startTime, double endTime) async {
    try {
      final response = await _apiProvider.post('/media/trim-audio', data: {
        'audioUrl': audioUrl,
        'startTime': startTime,
        'endTime': endTime,
      });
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
