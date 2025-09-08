import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/export_controller.dart';
import '../../../utils/constants/color_constants.dart';

class ExportOptions extends GetView<ExportController> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildQualityOption(),
        SizedBox(height: 20.h),
        _buildFormatOption(),
        SizedBox(height: 20.h),
        _buildFrameRateOption(),
      ],
    );
  }

  Widget _buildQualityOption() {
    return _buildOptionCard(
      title: 'Quality',
      child: Obx(() => Wrap(
        spacing: 10.w,
        children: controller.availableQualities.map((quality) {
          final isSelected = controller.selectedQuality.value == quality;
          return ChoiceChip(
            label: Text(quality),
            selected: isSelected,
            onSelected: (_) => controller.selectedQuality.value = quality,
            selectedColor: ColorConstants.primaryColor,
            backgroundColor: ColorConstants.darkSurfaceColor,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : ColorConstants.darkTextPrimaryColor,
            ),
          );
        }).toList(),
      )),
    );
  }

  Widget _buildFormatOption() {
    return _buildOptionCard(
      title: 'Format',
      child: Obx(() => DropdownButton<String>(
        value: controller.selectedFormat.value,
        dropdownColor: ColorConstants.darkSurfaceColor,
        style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
        items: controller.availableFormats.map((format) {
          return DropdownMenuItem(
            value: format,
            child: Text(format.toUpperCase()),
          );
        }).toList(),
        onChanged: (format) {
          if (format != null) {
            controller.selectedFormat.value = format;
          }
        },
      )),
    );
  }

  Widget _buildFrameRateOption() {
    return _buildOptionCard(
      title: 'Frame Rate',
      child: Obx(() => DropdownButton<int>(
        value: controller.selectedFrameRate.value,
        dropdownColor: ColorConstants.darkSurfaceColor,
        style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
        items: controller.availableFrameRates.map((fps) {
          return DropdownMenuItem(
            value: fps,
            child: Text('${fps} FPS'),
          );
        }).toList(),
        onChanged: (fps) {
          if (fps != null) {
            controller.selectedFrameRate.value = fps;
          }
        },
      )),
    );
  }

  Widget _buildOptionCard({required String title, required Widget child}) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}
