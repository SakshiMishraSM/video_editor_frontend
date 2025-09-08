import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/modules/admin/widgets/slide_builder.dart';
import '../../../controllers/template/slide_controller.dart';
import '../../../utils/constants/color_constants.dart';

class SlideEditorView extends GetView<SlideController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Row(
        children: [
          // Slide Timeline
          Container(
            width: 200.w,
            decoration: BoxDecoration(
              color: ColorConstants.darkSurfaceColor,
              border: Border(right: BorderSide(color: ColorConstants.darkBorderColor)),
            ),
            child: _buildSlideTimeline(),
          ),
          
          // Main Editor
          Expanded(child: _buildSlideEditor()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Slide Editor'),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        IconButton(
          onPressed: _addSlide,
          icon: Icon(Icons.add),
          tooltip: 'Add Slide',
        ),
        IconButton(
          onPressed: _previewSlides,
          icon: Icon(Icons.play_arrow),
          tooltip: 'Preview',
        ),
        TextButton(
          onPressed: _saveSlides,
          child: Text('Save', style: TextStyle(color: ColorConstants.primaryColor)),
        ),
      ],
    );
  }

  Widget _buildSlideTimeline() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
          ),
          child: Row(
            children: [
              Text(
                'Slides',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.darkTextPrimaryColor,
                ),
              ),
              Spacer(),
              Obx(() => Text(
                '${controller.slides.length}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              )),
            ],
          ),
        ),
        
        Expanded(
          child: Obx(() {
            if (controller.slides.isEmpty) {
              return _buildEmptySlides();
            }
            
            return ListView.builder(
              padding: EdgeInsets.all(8.w),
              itemCount: controller.slides.length,
              itemBuilder: (context, index) {
                final slide = controller.slides[index];
                final isSelected = controller.currentSlideIndex.value == index;
                
                return GestureDetector(
                  onTap: () => controller.setCurrentSlide(index),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 8.h),
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? ColorConstants.primaryColor.withOpacity(0.1)
                          : ColorConstants.darkBackgroundColor,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: isSelected 
                            ? ColorConstants.primaryColor 
                            : ColorConstants.darkBorderColor,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Slide Preview
                        Container(
                          width: double.infinity,
                          height: 60.h,
                          decoration: BoxDecoration(
                            color: ColorConstants.darkSurfaceColor,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: ColorConstants.darkTextSecondaryColor,
                              ),
                            ),
                          ),
                        ),
                        
                        SizedBox(height: 8.h),
                        
                        Text(
                          slide.name,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants.darkTextPrimaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        Text(
                          '${slide.duration.toInt()}s',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: ColorConstants.darkTextSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSlideEditor() {
    return Obx(() {
      if (controller.slides.isEmpty) {
        return _buildEmptyState();
      }
      
      final currentSlide = controller.currentSlide.value;
      if (currentSlide == null) {
        return _buildNoSelectionState();
      }
      
      return SlideBuilder(
        slide: currentSlide,
        onSlideChanged: (updatedSlide) {
          controller.updateSlide(controller.currentSlideIndex.value, updatedSlide);
        },
      );
    });
  }

  Widget _buildEmptySlides() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.slideshow,
            size: 48.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No slides',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.slideshow,
            size: 64.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No slides yet',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Add your first slide to get started',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
          SizedBox(height: 24.h),
          ElevatedButton.icon(
            onPressed: _addSlide,
            icon: Icon(Icons.add),
            label: Text('Add Slide'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoSelectionState() {
    return Center(
      child: Text(
        'Select a slide to edit',
        style: TextStyle(
          fontSize: 16.sp,
          color: ColorConstants.darkTextSecondaryColor,
        ),
      ),
    );
  }

  void _addSlide() {
    // Add new slide logic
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
              // Create slide
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _previewSlides() {
    Get.toNamed('/slide-preview');
  }

  void _saveSlides() {
    Get.snackbar('Success', 'Slides saved successfully');
  }
}
