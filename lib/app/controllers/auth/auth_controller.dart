import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/local_storage_provider.dart';
import '../../routes/app_pages.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();

  // Observables
  Rx<UserModel?> user = Rx<UserModel?>(null);
  RxBool isLoading = false.obs;
  RxBool isLoggedIn = false.obs;
  RxString errorMessage = ''.obs;

  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    usernameController.dispose();
    super.onClose();
  }

  // Check if user is already logged in
  Future<void> checkAuthStatus() async {
    try {
      final token = await _localStorage.getToken();
      if (token != null && token.isNotEmpty) {
        final userData = await _localStorage.getUser();
        if (userData != null) {
          user.value = UserModel.fromJson(userData);
          isLoggedIn.value = true;
        }
      }
    } catch (error) {
      print('Auth status check failed: $error');
    }
  }

  // Login
  Future<void> login() async {
    if (!_validateLoginForm()) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authRepository.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (result['success']) {
        user.value = UserModel.fromJson(result['data']['user']);
        isLoggedIn.value = true;
        
        await _localStorage.saveToken(result['data']['token']);
        await _localStorage.saveUser(result['data']['user']);

        Get.offAllNamed(Routes.HOME);
        Get.snackbar(
          'Success',
          'Login successful!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        errorMessage.value = result['message'] ?? 'Login failed';
      }
    } catch (error) {
      errorMessage.value = 'Login failed: $error';
    } finally {
      isLoading.value = false;
    }
  }

  // Register
  Future<void> register() async {
    if (!_validateRegisterForm()) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _authRepository.register(
        usernameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
        firstNameController.text.trim(),
        lastNameController.text.trim(),
      );

      if (result['success']) {
        user.value = UserModel.fromJson(result['data']['user']);
        isLoggedIn.value = true;
        
        await _localStorage.saveToken(result['data']['token']);
        await _localStorage.saveUser(result['data']['user']);

        Get.offAllNamed(Routes.HOME);
        Get.snackbar(
          'Success',
          'Registration successful!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        errorMessage.value = result['message'] ?? 'Registration failed';
      }
    } catch (error) {
      errorMessage.value = 'Registration failed: $error';
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      await _localStorage.clearAll();
      
      user.value = null;
      isLoggedIn.value = false;
      
      // Clear form controllers
      emailController.clear();
      passwordController.clear();
      firstNameController.clear();
      lastNameController.clear();
      usernameController.clear();
      
      Get.offAllNamed(Routes.LOGIN);
      Get.snackbar(
        'Success',
        'Logged out successfully',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
    } catch (error) {
      Get.snackbar(
        'Error',
        'Logout failed: $error',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Forgot Password
  Future<void> forgotPassword(String email) async {
    try {
      isLoading.value = true;
      
      final result = await _authRepository.forgotPassword(email);
      
      if (result['success']) {
        Get.snackbar(
          'Success',
          'Password reset email sent!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        errorMessage.value = result['message'] ?? 'Failed to send reset email';
      }
    } catch (error) {
      errorMessage.value = 'Failed to send reset email: $error';
    } finally {
      isLoading.value = false;
    }
  }

  // Reset Password
  Future<void> resetPassword(String token, String newPassword) async {
    try {
      isLoading.value = true;
      
      final result = await _authRepository.resetPassword(token, newPassword);
      
      if (result['success']) {
        Get.offAllNamed(Routes.LOGIN);
        Get.snackbar(
          'Success',
          'Password reset successfully!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        errorMessage.value = result['message'] ?? 'Password reset failed';
      }
    } catch (error) {
      errorMessage.value = 'Password reset failed: $error';
    } finally {
      isLoading.value = false;
    }
  }

  // Form validation
  bool _validateLoginForm() {
    if (emailController.text.trim().isEmpty) {
      errorMessage.value = 'Email is required';
      return false;
    }
    
    if (!GetUtils.isEmail(emailController.text.trim())) {
      errorMessage.value = 'Please enter a valid email';
      return false;
    }
    
    if (passwordController.text.isEmpty) {
      errorMessage.value = 'Password is required';
      return false;
    }
    
    if (passwordController.text.length < 6) {
      errorMessage.value = 'Password must be at least 6 characters';
      return false;
    }
    
    return true;
  }

  bool _validateRegisterForm() {
    if (firstNameController.text.trim().isEmpty) {
      errorMessage.value = 'First name is required';
      return false;
    }
    
    if (lastNameController.text.trim().isEmpty) {
      errorMessage.value = 'Last name is required';
      return false;
    }
    
    if (usernameController.text.trim().isEmpty) {
      errorMessage.value = 'Username is required';
      return false;
    }
    
    if (usernameController.text.trim().length < 3) {
      errorMessage.value = 'Username must be at least 3 characters';
      return false;
    }
    
    return _validateLoginForm();
  }

  // Clear error message
  void clearError() {
    errorMessage.value = '';
  }

  // Check if user has role
  bool hasRole(String role) {
    return user.value?.role == role;
  }

  // Check if user is admin
  bool get isAdmin => hasRole('admin');

  // Check if user is premium
  bool get isPremium => hasRole('premium') || hasRole('pro');
}
