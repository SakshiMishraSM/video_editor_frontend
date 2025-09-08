import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/export_controller.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/export_options.dart';

class ExportView extends GetView<ExportController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: AppBar(
        title: Text('Export Video'),
        backgroundColor: ColorConstants.darkSurfaceColor,
      ),
      body: Obx(() {
        if (controller.isExporting.value) {
          return _buildExportProgress();
        }
        return _buildExportOptions();
      }),
    );
  }

  Widget _buildExportOptions() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Export Settings'),
          SizedBox(height: 20.h),
          ExportOptions(),
          SizedBox(height: 30.h),
          _buildExportButton(),
        ],
      ),
    );
  }

  Widget _buildExportProgress() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            value: controller.exportProgress.value,
            strokeWidth: 6.w,
          ),
          SizedBox(height: 20.h),
          Text(
            '${(controller.exportProgress.value * 100).toInt()}%',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            controller.exportStatus.value,
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 30.h),
          ElevatedButton(
            onPressed: controller.cancelExport,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 15.h),
            ),
            child: Text('Cancel Export'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.bold,
        color: ColorConstants.darkTextPrimaryColor,
      ),
    );
  }

  Widget _buildExportButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          final videoController = Get.find<VideoEditorController>();
          final project = videoController.currentProject.value;
          if (project != null) {
            controller.startExport(project);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorConstants.primaryColor,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        child: Text(
          'Start Export',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
