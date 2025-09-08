import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/draft_controller.dart';
import '../../../utils/constants/color_constants.dart';

class AutoSaveIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DraftController>();

    return Obx(() {
      if (!controller.autoSaveEnabled.value) {
        return SizedBox.shrink();
      }

      return Container(
        margin: EdgeInsets.only(right: 8.w),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: _getStatusColor(controller).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.isSaving.value) ...[
              SizedBox(
                width: 12.w,
                height: 12.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor(controller)),
                ),
              ),
              SizedBox(width: 6.w),
            ] else ...[
              Icon(
                _getStatusIcon(controller),
                size: 12.sp,
                color: _getStatusColor(controller),
              ),
              SizedBox(width: 4.w),
            ],
            Text(
              controller.autoSaveStatus.value,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: _getStatusColor(controller),
              ),
            ),
          ],
        ),
      );
    });
  }

  Color _getStatusColor(DraftController controller) {
    if (controller.isSaving.value) {
      return ColorConstants.warningColor;
    }
    
    switch (controller.autoSaveStatus.value) {
      case 'Saved':
        return ColorConstants.successColor;
      case 'Save failed':
        return ColorConstants.errorColor;
      default:
        return ColorConstants.infoColor;
    }
  }

  IconData _getStatusIcon(DraftController controller) {
    switch (controller.autoSaveStatus.value) {
      case 'Saved':
        return Icons.check_circle;
      case 'Save failed':
        return Icons.error;
      default:
        return Icons.sync;
    }
  }
}
