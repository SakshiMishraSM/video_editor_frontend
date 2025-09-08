import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../routes/app_pages.dart';
import '../widgets/auth_form.dart';

class LoginView extends GetView<AuthController> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          body: SafeArea(
            child: _buildResponsiveLayout(context, sizingInformation),
          ),
        );
      },
    );
  }

  Widget _buildResponsiveLayout(BuildContext context, SizingInformation sizingInformation) {
    if (sizingInformation.deviceScreenType == DeviceScreenType.desktop) {
      return _buildDesktopLayout();
    } else {
      return _buildMobileLayout();
    }
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Left side - Branding
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              gradient: ColorConstants.primaryGradient,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_call,
                    size: 80.sp,
                    color: Colors.white,
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    'Video Editor Pro',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Create amazing videos with professional tools',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // Right side - Login form
        Expanded(
          child: Container(
            padding: EdgeInsets.all(40.w),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 400.w),
                child: _buildLoginForm(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          SizedBox(height: 60.h),
          
          // Logo and title
          Icon(
            Icons.video_call,
            size: 60.sp,
            color: ColorConstants.primaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'Video Editor Pro',
            style: TextStyle(
              color: ColorConstants.textPrimaryColor,
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Sign in to your account',
            style: TextStyle(
              color: ColorConstants.textSecondaryColor,
              fontSize: 16.sp,
            ),
          ),
          
          SizedBox(height: 40.h),
          
          _buildLoginForm(),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.textPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Enter your credentials to access your account',
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstants.textSecondaryColor,
          ),
        ),
        
        SizedBox(height: 32.h),
        
        // Error message
        Obx(() => controller.errorMessage.value.isNotEmpty
            ? Container(
                padding: EdgeInsets.all(12.w),
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: ColorConstants.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: ColorConstants.errorColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: ColorConstants.errorColor, size: 20.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        controller.errorMessage.value,
                        style: TextStyle(
                          color: ColorConstants.errorColor,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox.shrink()),
        
        // Email field
        AuthForm(
          controller: controller.emailController,
          label: 'Email',
          hint: 'Enter your email',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => controller.clearError(),
        ),
        
        SizedBox(height: 16.h),
        
        // Password field
        AuthForm(
          controller: controller.passwordController,
          label: 'Password',
          hint: 'Enter your password',
          prefixIcon: Icons.lock_outline,
          isPassword: true,
          onChanged: (_) => controller.clearError(),
        ),
        
        SizedBox(height: 12.h),
        
        // Forgot password
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _showForgotPasswordDialog(),
            child: Text(
              'Forgot Password?',
              style: TextStyle(
                color: ColorConstants.primaryColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        
        SizedBox(height: 24.h),
        
        // Login button
        Obx(() => ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.login,
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorConstants.primaryColor,
            padding: EdgeInsets.symmetric(vertical: 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          child: controller.isLoading.value
              ? SizedBox(
                  width: 20.w,
                  height: 20.h,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  'Sign In',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        )),
        
        SizedBox(height: 24.h),
        
        // Sign up link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Don't have an account? ",
              style: TextStyle(
                color: ColorConstants.textSecondaryColor,
                fontSize: 14.sp,
              ),
            ),
            GestureDetector(
              onTap: () => Get.toNamed(Routes.SIGNUP),
              child: Text(
                'Sign Up',
                style: TextStyle(
                  color: ColorConstants.primaryColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showForgotPasswordDialog() {
    final emailController = TextEditingController();
    
    Get.dialog(
      AlertDialog(
        title: Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your email address to receive reset instructions.'),
            SizedBox(height: 16.h),
            AuthForm(
              controller: emailController,
              label: 'Email',
              hint: 'Enter your email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (emailController.text.trim().isNotEmpty) {
                controller.forgotPassword(emailController.text.trim());
                Get.back();
              }
            },
            child: Text('Send Reset Link'),
          ),
        ],
      ),
    );
  }
}
