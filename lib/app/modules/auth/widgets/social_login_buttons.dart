import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/auth/auth_controller.dart';
import '../../../utils/constants/color_constants.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Column(
      children: [
        _buildSocialButton(
          'Continue with Google',
          'assets/icons/google.png',
          Colors.white,
          Colors.black87,
          () => authController.signInWithGoogle(),
        ),
        
        SizedBox(height: 12.h),
        
        _buildSocialButton(
          'Continue with Facebook',
          'assets/icons/facebook.png',
          Color(0xFF1877F2),
          Colors.white,
          () => authController.signInWithFacebook(),
        ),
        
        SizedBox(height: 12.h),
        
        _buildSocialButton(
          'Continue with Apple',
          'assets/icons/apple.png',
          Colors.black,
          Colors.white,
          () => authController.signInWithApple(),
        ),
        
        SizedBox(height: 12.h),
        
        _buildSocialButton(
          'Continue with Twitter',
          'assets/icons/twitter.png',
          Color(0xFF1DA1F2),
          Colors.white,
          () => authController.signInWithTwitter(),
        ),
      ],
    );
  }

  Widget _buildSocialButton(
    String text,
    String iconPath,
    Color backgroundColor,
    Color textColor,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: 1,
          shadowColor: ColorConstants.shadowColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
            side: backgroundColor == Colors.white 
                ? BorderSide(color: ColorConstants.borderColor)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              iconPath,
              width: 24.w,
              height: 24.h,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  _getIconForProvider(text),
                  size: 24.sp,
                  color: textColor,
                );
              },
            ),
            
            SizedBox(width: 12.w),
            
            Text(
              text,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForProvider(String text) {
    if (text.contains('Google')) return Icons.g_mobiledata;
    if (text.contains('Facebook')) return Icons.facebook;
    if (text.contains('Apple')) return Icons.apple;
    if (text.contains('Twitter')) return Icons.alternate_email;
    return Icons.login;
  }
}
