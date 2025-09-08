import 'package:get/get.dart';
import '../providers/api_provider.dart';

class AdminRepository {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _apiProvider.get('/admin/dashboard');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> getUsers() async {
    try {
      final response = await _apiProvider.get('/admin/users');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> deleteUser(String userId) async {
    try {
      final response = await _apiProvider.delete('/admin/users/$userId');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> toggleUserStatus(String userId, bool isActive) async {
    try {
      final response = await _apiProvider.put('/admin/users/$userId/status', data: {
        'isActive': isActive,
      });
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> getRecentActivity() async {
    try {
      final response = await _apiProvider.get('/admin/activity');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }

  Future<Map<String, dynamic>> getAnalytics() async {
    try {
      final response = await _apiProvider.get('/admin/analytics');
      return {'success': true, 'data': response.data};
    } catch (error) {
      return {'success': false, 'message': error.toString()};
    }
  }
}
