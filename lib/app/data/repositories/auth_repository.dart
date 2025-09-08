import 'package:get/get.dart';
import '../providers/api_provider.dart';

class AuthRepository {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiProvider.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      return response.data;
    } catch (error) {
      throw _handleError(error);
    }
  }

  Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
    String firstName,
    String lastName,
  ) async {
    try {
      final response = await _apiProvider.post('/auth/register', data: {
        'username': username,
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      });

      return response.data;
    } catch (error) {
      throw _handleError(error);
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiProvider.get('/auth/me');
      return response.data;
    } catch (error) {
      throw _handleError(error);
    }
  }

  Future<void> logout() async {
    try {
      await _apiProvider.post('/auth/logout');
    } catch (error) {
      // Don't throw error for logout, just log it
      print('Logout error: $error');
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _apiProvider.post('/auth/forgot-password', data: {
        'email': email,
      });
      return response.data;
    } catch (error) {
      throw _handleError(error);
    }
  }

  Future<Map<String, dynamic>> resetPassword(String token, String password) async {
    try {
      final response = await _apiProvider.post('/auth/reset-password/$token', data: {
        'password': password,
      });
      return response.data;
    } catch (error) {
      throw _handleError(error);
    }
  }

  Future<Map<String, dynamic>> verifyEmail(String token) async {
    try {
      final response = await _apiProvider.get('/auth/verify/$token');
      return response.data;
    } catch (error) {
      throw _handleError(error);
    }
  }

  String _handleError(dynamic error) {
    if (error.response != null) {
      final data = error.response.data;
      if (data != null && data['message'] != null) {
        return data['message'];
      }
    }
    return 'An error occurred';
  }
}
