import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:dio/dio.dart';
import '../data/providers/api_provider.dart';

class FileUploadService extends GetxService {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final Dio _dio = Dio();

  Future<FileUploadService> init() async {
    return this;
  }

  Future<String?> uploadFile(String filePath, {
    String? fileName,
    Function(double)? onProgress,
  }) async {
    try {
      fileName ??= filePath.split('/').last;
      
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post(
        '${_apiProvider.baseUrl}/upload',
        data: formData,
        onSendProgress: (sent, total) {
          if (onProgress != null && total > 0) {
            onProgress(sent / total);
          }
        },
        options: Options(
          headers: _apiProvider.headers,
        ),
      );

      if (response.statusCode == 200) {
        return response.data['url'];
      }
      
      return null;
    } catch (error) {
      print('Upload error: $error');
      return null;
    }
  }

  Future<List<String>> uploadMultipleFiles(
    List<String> filePaths, {
    Function(double)? onProgress,
  }) async {
    List<String> uploadedUrls = [];
    
    for (int i = 0; i < filePaths.length; i++) {
      final url = await uploadFile(
        filePaths[i],
        onProgress: (progress) {
          final totalProgress = (i + progress) / filePaths.length;
          onProgress?.call(totalProgress);
        },
      );
      
      if (url != null) {
        uploadedUrls.add(url);
      }
    }
    
    return uploadedUrls;
  }

  Future<bool> deleteFile(String fileUrl) async {
    try {
      final response = await _apiProvider.delete('/upload', data: {'url': fileUrl});
      return response.statusCode == 200;
    } catch (error) {
      print('Delete file error: $error');
      return false;
    }
  }
}
