import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/template/template_preview_controller.dart';
import '../../../utils/constants/color_constants.dart';

class TemplatePreviewView extends GetView<TemplatePreviewController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildPreviewArea()),
          _buildControlsArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Obx(() => Text(
        controller.template.value?.name ?? 'Template Preview',
      )),
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      actions: [
        TextButton(
          onPressed: _useTemplate,
          child: Text(
            'Use Template',
            style: TextStyle(color: ColorConstants.primaryColor),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewArea() {
    return Container(
      width: double.infinity,
      child: Obx(() {
        final template = controller.template.value;
        if (template == null) {
          return Center(
            child: Text(
              'No template loaded',
              style: TextStyle(color: Colors.white, fontSize: 18.sp),
            ),
          );
        }

        return Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Stack(
                children: [
                  // Template preview content
                  _buildTemplateContent(),
                  
                  // Play overlay
                  if (!controller.isPlaying.value)
                    Center(
                      child: GestureDetector(
                        onTap: controller.play,
                        child: Container(
                          padding: EdgeInsets.all(20.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 48.sp,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildTemplateContent() {
    return Obx(() {
      final template = controller.template.value;
      if (template == null || template.slides.isEmpty) {
        return Center(
          child: Text(
            'Empty template',
            style: TextStyle(color: Colors.white54, fontSize: 16.sp),
          ),
        );
      }

      final currentSlide = template.slides[controller.currentSlideIndex.value];
      
      return Container(
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                currentSlide.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Slide ${controller.currentSlideIndex.value + 1} of ${template.slides.length}',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildControlsArea() {
    return Container(
      padding: EdgeInsets.all(20.w),
      color: ColorConstants.darkSurfaceColor,
      child: Column(
        children: [
          // Progress bar
          Obx(() => LinearProgressIndicator(
            value: controller.progress,
            backgroundColor: Colors.grey[700],
            valueColor: AlwaysStoppedAnimation<Color>(ColorConstants.primaryColor),
          )),
          
          SizedBox(height: 16.h),
          
          // Playback controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: controller.previousSlide,
                icon: Icon(Icons.skip_previous, color: Colors.white),
              ),
              
              SizedBox(width: 16.w),
              
              Obx(() => IconButton(
                onPressed: controller.isPlaying.value ? controller.pause : controller.play,
                icon: Icon(
                  controller.isPlaying.value ? Icons.pause : Icons.play_arrow,
                  color: ColorConstants.primaryColor,
                  size: 32.sp,
                ),
              )),
              
              SizedBox(width: 16.w),
              
              IconButton(
                onPressed: controller.nextSlide,
                icon: Icon(Icons.skip_next, color: Colors.white),
              ),
              
              SizedBox(width: 32.w),
              
              IconButton(
                onPressed: controller.stop,
                icon: Icon(Icons.stop, color: Colors.white),
              ),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          // Time display
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(controller.currentTime.value),
                style: TextStyle(color: Colors.white, fontSize: 12.sp),
              ),
              Text(
                _formatDuration(controller.totalDuration.value),
                style: TextStyle(color: Colors.white, fontSize: 12.sp),
              ),
            ],
          )),
        ],
      ),
    );
  }

  String _formatDuration(double seconds) {
    final duration = Duration(seconds: seconds.round());
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _useTemplate() {
    final template = controller.template.value;
    if (template != null) {
      Get.offNamed('/video-editor', arguments: {'template': template});
    }
  }
}
