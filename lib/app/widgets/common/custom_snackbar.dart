import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/color_constants.dart';

enum SnackbarType { success, error, warning, info }

class CustomSnackbar {
  static void show(
    String message, {
    SnackbarType type = SnackbarType.info,
    Duration? duration,
    String? title,
    Widget? icon,
    VoidCallback? onTap,
  }) {
    Get.snackbar(
      title ?? '',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: _getBackgroundColor(type),
      colorText: Colors.white,
      margin: EdgeInsets.all(16.w),
      borderRadius: 12.r,
      duration: duration ?? Duration(seconds: 3),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
      animationDuration: Duration(milliseconds: 800),
      icon: icon ?? _getIcon(type),
      shouldIconPulse: false,
      onTap: onTap != null ? (_) => onTap() : null,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 10,
          offset: Offset(0, 5),
        ),
      ],
    );
  }

  static void success(String message, {String? title}) {
    show(
      message,
      type: SnackbarType.success,
      title: title ?? 'Success',
    );
  }

  static void error(String message, {String? title}) {
    show(
      message,
      type: SnackbarType.error,
      title: title ?? 'Error',
    );
  }

  static void warning(String message, {String? title}) {
    show(
      message,
      type: SnackbarType.warning,
      title: title ?? 'Warning',
    );
  }

  static void info(String message, {String? title}) {
    show(
      message,
      type: SnackbarType.info,
      title: title ?? 'Info',
    );
  }

  static Color _getBackgroundColor(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return ColorConstants.successColor;
      case SnackbarType.error:
        return ColorConstants.errorColor;
      case SnackbarType.warning:
        return ColorConstants.warningColor;
      case SnackbarType.info:
        return ColorConstants.infoColor;
    }
  }

  static Widget _getIcon(SnackbarType type) {
    IconData iconData;
    switch (type) {
      case SnackbarType.success:
        iconData = Icons.check_circle;
        break;
      case SnackbarType.error:
        iconData = Icons.error;
        break;
      case SnackbarType.warning:
        iconData = Icons.warning;
        break;
      case SnackbarType.info:
        iconData = Icons.info;
        break;
    }
    
    return Icon(
      iconData,
      color: Colors.white,
      size: 24.sp,
    );
  }
}
