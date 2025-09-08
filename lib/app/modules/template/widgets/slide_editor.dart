import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/template/slide_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../data/models/slide_model.dart';

class SlideEditor extends StatelessWidget {
  final SlideController controller = Get.find<SlideController>();

  @override
  Widget build(BuildContext context) {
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
          _buildHeader(),
          SizedBox(height: 16.h),
          Expanded(child: _buildSlideContent()),
          SizedBox(height: 16.h),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          'Slide Editor',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        Spacer(),
        Obx(() => Text(
          'Slide ${controller.currentSlideIndex.value + 1} of ${controller.slides.length}',
          style: TextStyle(
            fontSize: 12.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
        )),
      ],
    );
  }

  Widget _buildSlideContent() {
    return Obx(() {
      if (controller.slides.isEmpty) {
        return _buildEmptyState();
      }

      final slide = controller.slides[controller.currentSlideIndex.value];
      return _buildSlideEditingArea(slide);
    });
  }

  Widget _buildEmptyState() {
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
            'No slides available',
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 16.h),
          ElevatedButton.icon(
            onPressed: _addSlide,
            icon: Icon(Icons.add),
            label: Text('Add Slide'),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideEditingArea(SlideModel slide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Slide properties
        TextFormField(
          initialValue: slide.name,
          decoration: InputDecoration(
            labelText: 'Slide Name',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            final updatedSlide = slide.copyWith(name: value);
            controller.updateSlide(controller.currentSlideIndex.value, updatedSlide);
          },
        ),
        
        SizedBox(height: 12.h),
        
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: slide.duration.toString(),
                decoration: InputDecoration(
                  labelText: 'Duration (seconds)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final duration = double.tryParse(value) ?? slide.duration;
                  final updatedSlide = slide.copyWith(duration: duration);
                  controller.updateSlide(controller.currentSlideIndex.value, updatedSlide);
                },
              ),
            ),
            SizedBox(width: 12.w),
            ElevatedButton(
              onPressed: () => _previewSlide(slide),
              child: Text('Preview'),
            ),
          ],
        ),
        
        SizedBox(height: 16.h),
        
        // Background settings
        Text(
          'Background',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        
        SizedBox(height: 8.h),
        
        Container(
          height: 100.h,
          decoration: BoxDecoration(
            color: _getBackgroundColor(slide.background),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: ColorConstants.darkBorderColor),
          ),
          child: Center(
            child: Text(
              'Background Preview',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        IconButton(
          onPressed: () => controller.previousSlide(),
          icon: Icon(Icons.skip_previous, color: ColorConstants.primaryColor),
        ),
        IconButton(
          onPressed: () => controller.nextSlide(),
          icon: Icon(Icons.skip_next, color: ColorConstants.primaryColor),
        ),
        
        Spacer(),
        
        OutlinedButton.icon(
          onPressed: _duplicateSlide,
          icon: Icon(Icons.copy),
          label: Text('Duplicate'),
        ),
        
        SizedBox(width: 8.w),
        
        OutlinedButton.icon(
          onPressed: _deleteSlide,
          icon: Icon(Icons.delete, color: Colors.red),
          label: Text('Delete', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }

  Color _getBackgroundColor(SlideBackground background) {
    if (background.type == 'color') {
      try {
        return Color(int.parse(background.value.replaceFirst('#', '0xFF')));
      } catch (e) {
        return Colors.black;
      }
    }
    return Colors.black;
  }

  void _addSlide() {
    controller.addSlide(SlideModel(
      name: 'New Slide',
      duration: 3.0,
      background: SlideBackground(type: 'color', value: '#000000'),
      layers: [],
    ));
  }

  void _previewSlide(SlideModel slide) {
    Get.snackbar('Preview', 'Previewing ${slide.name}');
  }

  void _duplicateSlide() {
    final currentIndex = controller.currentSlideIndex.value;
    if (currentIndex < controller.slides.length) {
      controller.duplicateSlide(currentIndex);
    }
  }

  void _deleteSlide() {
    final currentIndex = controller.currentSlideIndex.value;
    if (currentIndex < controller.slides.length) {
      Get.dialog(
        AlertDialog(
          title: Text('Delete Slide'),
          content: Text('Are you sure you want to delete this slide?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                controller.removeSlide(currentIndex);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }
}
