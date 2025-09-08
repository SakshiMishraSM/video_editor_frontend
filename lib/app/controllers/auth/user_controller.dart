import 'package:get/get.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class UserController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  
  Rx<UserModel?> user = Rx<UserModel?>(null);
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
  }

  Future<void> loadUserProfile() async {
    try {
      isLoading.value = true;
      final result = await _authRepository.getProfile();
      if (result['success']) {
        user.value = UserModel.fromJson(result['data']);
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to load profile: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> userData) async {
    try {
      isLoading.value = true;
      final result = await _authRepository.updateProfile(userData);
      if (result['success']) {
        user.value = UserModel.fromJson(result['data']);
        Get.snackbar('Success', 'Profile updated successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to update profile: $error');
    } finally {
      isLoading.value = false;
    }
  }
}
