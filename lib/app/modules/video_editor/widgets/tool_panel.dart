import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';

class ToolPanel extends GetView<VideoEditorController> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60.w,
      color: ColorConstants.darkSurfaceColor,
      child: Column(
        children: [
          _buildToolButton(
            icon: Icons.settings_accessibility_outlined,
            label: 'Select',
            onTap: () => controller.setTool('select'),
            isSelected: controller.currentTool.value == 'select',
          ),
          _buildToolButton(
            icon: Icons.content_cut,
            label: 'Cut',
            onTap: () => controller.setTool('cut'),
            isSelected: controller.currentTool.value == 'cut',
          ),
          _buildToolButton(
            icon: Icons.crop,
            label: 'Crop',
            onTap: () => controller.setTool('crop'),
            isSelected: controller.currentTool.value == 'crop',
          ),
          _buildToolButton(
            icon: Icons.rotate_90_degrees_ccw,
            label: 'Rotate',
            onTap: () => controller.setTool('rotate'),
            isSelected: controller.currentTool.value == 'rotate',
          ),
          _buildToolButton(
            icon: Icons.flip,
            label: 'Flip',
            onTap: () => controller.setTool('flip'),
            isSelected: controller.currentTool.value == 'flip',
          ),
          _buildToolButton(
            icon: Icons.text_fields,
            label: 'Text',
            onTap: () => controller.setTool('text'),
            isSelected: controller.currentTool.value == 'text',
          ),
          _buildToolButton(
            icon: Icons.brush,
            label: 'Draw',
            onTap: () => controller.setTool('draw'),
            isSelected: controller.currentTool.value == 'draw',
          ),
          _buildToolButton(
            icon: Icons.blur_on,
            label: 'Blur',
            onTap: () => controller.setTool('blur'),
            isSelected: controller.currentTool.value == 'blur',
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50.w,
        height: 50.h,
        margin: EdgeInsets.symmetric(vertical: 4.h),
        decoration: BoxDecoration(
          color: isSelected 
              ? ColorConstants.primaryColor 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected 
                ? ColorConstants.primaryColor 
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected 
                  ? Colors.white 
                  : ColorConstants.darkTextSecondaryColor,
              size: 20.sp,
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                color: isSelected 
                    ? Colors.white 
                    : ColorConstants.darkTextSecondaryColor,
                fontSize: 8.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
