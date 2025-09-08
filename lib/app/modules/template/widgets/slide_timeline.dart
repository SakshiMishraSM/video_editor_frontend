import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/template/slide_controller.dart';
import '../../../utils/constants/color_constants.dart';
import 'slide_thumbnail.dart';

class SlideTimeline extends StatelessWidget {
  final SlideController controller = Get.find<SlideController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(top: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Column(
        children: [
          _buildTimelineHeader(),
          Expanded(child: _buildTimelineContent()),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.timeline,
            color: ColorConstants.primaryColor,
            size: 16.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            'Slide Timeline',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.darkTextPrimaryColor,
            ),
          ),
          
          Spacer(),
          
          Obx(() => Text(
            '${controller.slides.length} slides',
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          )),
          
          SizedBox(width: 16.w),
          
          IconButton(
            onPressed: _addSlide,
            icon: Icon(Icons.add, color: ColorConstants.primaryColor),
            iconSize: 20.sp,
            constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineContent() {
    return Obx(() {
      if (controller.slides.isEmpty) {
        return _buildEmptyTimeline();
      }

      return ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        itemCount: controller.slides.length,
        itemBuilder: (context, index) {
          final slide = controller.slides[index];
          final isSelected = controller.currentSlideIndex.value == index;
          
          return SlideThumbnail(
            slide: slide,
            index: index,
            isSelected: isSelected,
            onTap: () => controller.setCurrentSlide(index),
          );
        },
      );
    });
  }

  Widget _buildEmptyTimeline() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.slideshow,
            size: 32.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 8.h),
          Text(
            'No slides in timeline',
            style: TextStyle(
              fontSize: 12.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          ElevatedButton.icon(
            onPressed: _addSlide,
            icon: Icon(Icons.add, size: 16.sp),
            label: Text('Add Slide', style: TextStyle(fontSize: 11.sp)),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            ),
          ),
        ],
      ),
    );
  }

  void _addSlide() {
    Get.dialog(
      AlertDialog(
        title: Text('Add New Slide'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Slide Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              decoration: InputDecoration(
                labelText: 'Duration (seconds)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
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
              Get.back();
              // Add slide logic here
              Get.snackbar('Success', 'Slide added to timeline');
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
}
