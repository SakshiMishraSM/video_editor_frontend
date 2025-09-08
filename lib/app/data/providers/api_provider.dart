import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:nyota_video_editor_frontend/app/utils/constants/api_constants.dart';

import 'local_storage_provider.dart';

class ApiProvider {
  late Dio _dio;
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();

  ApiProvider() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: Duration(milliseconds: ApiConstants.connectTimeout),
      receiveTimeout: Duration(milliseconds: ApiConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _addInterceptors();
  }

  void _addInterceptors() {
    // Request interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add auth token if available
        final token = await _localStorage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        handler.next(response);
      },
      onError: (error, handler) {
        _handleError(error);
        handler.next(error);
      },
    ));

    // Logging interceptor
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print(obj),
    ));
  }

  void _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        Get.snackbar('Error', 'Connection timeout');
        break;
      case DioExceptionType.receiveTimeout:
        Get.snackbar('Error', 'Receive timeout');
        break;
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          // Unauthorized - clear token and redirect to login
          _localStorage.clearAll();
          Get.offAllNamed('/login');
        }
        break;
      case DioExceptionType.connectionError:
        Get.snackbar('Error', 'Network connection failed');
        break;
      default:
        Get.snackbar('Error', 'Something went wrong');
    }
  }

  // GET request
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } catch (error) {
      throw error;
    }
  }

  // POST request
  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.post(path, data: data, queryParameters: queryParameters);
    } catch (error) {
      throw error;
    }
  }

  // PUT request
  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } catch (error) {
      throw error;
    }
  }

  // DELETE request
  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } catch (error) {
      throw error;
    }
  }

  // Upload file
  Future<Response> uploadFile(String path, String filePath, {
    Map<String, dynamic>? data,
    String fieldName = 'file',
    ProgressCallback? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
        ...?data,
      });

      return await _dio.post(
        path,
        data: formData,
        onSendProgress: onProgress,
      );
    } catch (error) {
      throw error;
    }
  }

  // Upload multiple files
  Future<Response> uploadMultipleFiles(String path, List<String> filePaths, {
    Map<String, dynamic>? data,
    String fieldName = 'files',
    ProgressCallback? onProgress,
  }) async {
    try {
      final files = await Future.wait(
        filePaths.map((path) => MultipartFile.fromFile(path))
      );

      final formData = FormData.fromMap({
        fieldName: files,
        ...?data,
      });

      return await _dio.post(
        path,
        data: formData,
        onSendProgress: onProgress,
      );
    } catch (error) {
      throw error;
    }
  }

  // Download file
  Future<Response> downloadFile(String path, String savePath, {
    ProgressCallback? onProgress,
  }) async {
    try {
      return await _dio.download(
        path,
        savePath,
        onReceiveProgress: onProgress,
      );
    } catch (error) {
      throw error;
    }
  }
}
