import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../routes/app_pages.dart';
import '../widgets/auth_form.dart';

class SignupView extends GetView<AuthController> {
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
                    'Join thousands of creators making amazing videos',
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
        
        // Right side - Signup form
        Expanded(
          child: Container(
            padding: EdgeInsets.all(40.w),
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 400.w),
                  child: _buildSignupForm(),
                ),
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
          SizedBox(height: 40.h),
          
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
            'Create your account',
            style: TextStyle(
              color: ColorConstants.textSecondaryColor,
              fontSize: 16.sp,
            ),
          ),
          
          SizedBox(height: 30.h),
          
          _buildSignupForm(),
        ],
      ),
    );
  }

  Widget _buildSignupForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Create Account',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.textPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Enter your information to get started',
          style: TextStyle(
            fontSize: 14.sp,
            color: ColorConstants.textSecondaryColor,
          ),
        ),
        
        SizedBox(height: 24.h),
        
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
        
        // First Name
        AuthForm(
          controller: controller.firstNameController,
          label: 'First Name',
          hint: 'Enter your first name',
          prefixIcon: Icons.person_outline,
          onChanged: (_) => controller.clearError(),
        ),
        
        SizedBox(height: 16.h),
        
        // Last Name
        AuthForm(
          controller: controller.lastNameController,
          label: 'Last Name',
          hint: 'Enter your last name',
          prefixIcon: Icons.person_outline,
          onChanged: (_) => controller.clearError(),
        ),
        
        SizedBox(height: 16.h),
        
        // Username
        AuthForm(
          controller: controller.usernameController,
          label: 'Username',
          hint: 'Choose a username',
          prefixIcon: Icons.alternate_email,
          onChanged: (_) => controller.clearError(),
        ),
        
        SizedBox(height: 16.h),
        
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
          hint: 'Create a password',
          prefixIcon: Icons.lock_outline,
          isPassword: true,
          onChanged: (_) => controller.clearError(),
        ),
        
        SizedBox(height: 20.h),
        
        // Terms and conditions
        Row(
          children: [
            Icon(
              Icons.info_outline,
              color: ColorConstants.textSecondaryColor,
              size: 16.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'By signing up, you agree to our Terms of Service and Privacy Policy',
                style: TextStyle(
                  color: ColorConstants.textSecondaryColor,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 24.h),
        
        // Signup button
        Obx(() => ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.register,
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
                  'Create Account',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        )),
        
        SizedBox(height: 24.h),
        
        // Login link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Already have an account? ',
              style: TextStyle(
                color: ColorConstants.textSecondaryColor,
                fontSize: 14.sp,
              ),
            ),
            GestureDetector(
              onTap: () => Get.toNamed(Routes.LOGIN),
              child: Text(
                'Sign In',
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
}
