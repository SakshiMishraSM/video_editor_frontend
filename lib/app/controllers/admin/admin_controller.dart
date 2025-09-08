import 'package:get/get.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/models/user_model.dart';

class AdminController extends GetxController {
  final AdminRepository _adminRepository = Get.find<AdminRepository>();
  
  // Dashboard data
  RxInt totalUsers = 0.obs;
  RxInt totalProjects = 0.obs;
  RxInt totalTemplates = 0.obs;
  RxInt activeUsers = 0.obs;
  
  // Recent activity
  RxList<Map<String, dynamic>> recentActivity = <Map<String, dynamic>>[].obs;
  RxList<UserModel> recentUsers = <UserModel>[].obs;
  
  // Loading states
  RxBool isDashboardLoading = false.obs;
  RxBool isUsersLoading = false.obs;
  
  // Analytics data
  RxMap<String, dynamic> analyticsData = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isDashboardLoading.value = true;
      
      final dashboardData = await _adminRepository.getDashboardStats();
      if (dashboardData['success']) {
        final data = dashboardData['data'];
        totalUsers.value = data['totalUsers'] ?? 0;
        totalProjects.value = data['totalProjects'] ?? 0;
        totalTemplates.value = data['totalTemplates'] ?? 0;
        activeUsers.value = data['activeUsers'] ?? 0;
      }
      
      await loadRecentActivity();
      await loadAnalytics();
    } catch (error) {
      Get.snackbar('Error', 'Failed to load dashboard data: $error');
    } finally {
      isDashboardLoading.value = false;
    }
  }

  Future<void> loadRecentActivity() async {
    try {
      final result = await _adminRepository.getRecentActivity();
      if (result['success']) {
        recentActivity.assignAll(List<Map<String, dynamic>>.from(result['data']));
      }
    } catch (error) {
      print('Failed to load recent activity: $error');
    }
  }

  Future<void> loadAnalytics() async {
    try {
      final result = await _adminRepository.getAnalytics();
      if (result['success']) {
        analyticsData.assignAll(result['data']);
      }
    } catch (error) {
      print('Failed to load analytics: $error');
    }
  }

  Future<void> loadUsers() async {
    try {
      isUsersLoading.value = true;
      
      final result = await _adminRepository.getUsers();
      if (result['success']) {
        recentUsers.assignAll(
          (result['data'] as List)
              .map((userData) => UserModel.fromJson(userData))
              .toList()
        );
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to load users: $error');
    } finally {
      isUsersLoading.value = false;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      final result = await _adminRepository.deleteUser(userId);
      if (result['success']) {
        recentUsers.removeWhere((user) => user.id == userId);
        totalUsers.value = totalUsers.value - 1;
        Get.snackbar('Success', 'User deleted successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to delete user: $error');
    }
  }

  Future<void> toggleUserStatus(String userId, bool isActive) async {
    try {
      final result = await _adminRepository.toggleUserStatus(userId, isActive);
      if (result['success']) {
        final userIndex = recentUsers.indexWhere((user) => user.id == userId);
        if (userIndex >= 0) {
          recentUsers[userIndex] = recentUsers[userIndex].copyWith(isActive: isActive);
        }
        Get.snackbar('Success', 'User status updated');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to update user status: $error');
    }
  }

  void refreshDashboard() {
    loadDashboardData();
  }
}
