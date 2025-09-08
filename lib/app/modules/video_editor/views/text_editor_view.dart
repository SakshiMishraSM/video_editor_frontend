import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/controllers/video_editor/text_controller.dart';
import 'package:nyota_video_editor_frontend/app/modules/video_editor/widgets/color_picker.dart';
import 'package:nyota_video_editor_frontend/app/utils/constants/app_constants.dart';

import '../../../utils/constants/color_constants.dart';

class TextEditorView extends GetView<TextController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildTextEditor()),
          _buildTextControls(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Text Editor'),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Done', style: TextStyle(color: ColorConstants.primaryColor)),
        ),
      ],
    );
  }

  Widget _buildTextEditor() {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Center(
        child: Container(
          width: double.infinity,
          height: 200.h,
          decoration: BoxDecoration(
            border: Border.all(color: ColorConstants.darkBorderColor),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Obx(() => TextField(
            controller: controller.textController,
            style: TextStyle(
              fontSize: controller.fontSize.value,
              fontFamily: controller.fontFamily.value,
              fontWeight: _getFontWeight(controller.fontWeight.value),
              color: Color(int.parse(controller.textColor.value.replaceFirst('#', '0xFF'))),
            ),
            decoration: InputDecoration(
              hintText: 'Enter your text here',
              hintStyle: TextStyle(color: ColorConstants.darkTextHintColor),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16.w),
            ),
            textAlign: _getTextAlign(controller.textAlign.value),
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
          )),
        ),
      ),
    );
  }

  Widget _buildTextControls() {
    return Container(
      height: 300.h,
      color: ColorConstants.darkSurfaceColor,
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildFontSection(),
            _buildStyleSection(),
            _buildColorSection(),
            _buildEffectsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFontSection() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Font'),
          SizedBox(height: 12.h),
          
          // Font Family
          Row(
            children: [
              Expanded(
                child: Obx(() => DropdownButton<String>(
                  value: controller.fontFamily.value,
                  dropdownColor: ColorConstants.darkSurfaceColor,
                  style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
                  isExpanded: true,
                  items: AppConstants.availableFonts.map((font) {
                    return DropdownMenuItem(value: font, child: Text(font));
                  }).toList(),
                  onChanged: (font) => controller.setFontFamily(font!),
                )),
              ),
              SizedBox(width: 12.w),
              
              // Font Size
              SizedBox(
                width: 80.w,
                child: Obx(() => Column(
                  children: [
                    Text('Size', style: TextStyle(color: ColorConstants.darkTextSecondaryColor, fontSize: 12.sp)),
                    Slider(
                      value: controller.fontSize.value,
                      min: 12,
                      max: 72,
                      divisions: 60,
                      activeColor: ColorConstants.primaryColor,
                      onChanged: controller.setFontSize,
                    ),
                    Text('${controller.fontSize.value.toInt()}', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
                  ],
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStyleSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Style'),
          SizedBox(height: 12.h),
          
          Row(
            children: [
              // Font Weight
              Expanded(
                child: Obx(() => DropdownButton<String>(
                  value: controller.fontWeight.value,
                  dropdownColor: ColorConstants.darkSurfaceColor,
                  style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
                  isExpanded: true,
                  items: ['normal', 'bold', 'light', 'medium'].map((weight) {
                    return DropdownMenuItem(value: weight, child: Text(weight.capitalize!));
                  }).toList(),
                  onChanged: (weight) => controller.setFontWeight(weight!),
                )),
              ),
              SizedBox(width: 12.w),
              
              // Text Align
              Expanded(
                child: Obx(() => DropdownButton<String>(
                  value: controller.textAlign.value,
                  dropdownColor: ColorConstants.darkSurfaceColor,
                  style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
                  isExpanded: true,
                  items: ['left', 'center', 'right', 'justify'].map((align) {
                    return DropdownMenuItem(value: align, child: Text(align.capitalize!));
                  }).toList(),
                  onChanged: (align) => controller.setTextAlign(align!),
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColorSection() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Colors'),
          SizedBox(height: 12.h),
          
          Row(
            children: [
              // Text Color
              Expanded(
                child: Column(
                  children: [
                    Text('Text Color', style: TextStyle(color: ColorConstants.darkTextSecondaryColor)),
                    SizedBox(height: 8.h),
                    GestureDetector(
                      onTap: () => _showColorPicker('text'),
                      child: Obx(() => Container(
                        width: 60.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: Color(int.parse(controller.textColor.value.replaceFirst('#', '0xFF'))),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: ColorConstants.darkBorderColor),
                        ),
                      )),
                    ),
                  ],
                ),
              ),
              
              // Background Color
              Expanded(
                child: Column(
                  children: [
                    Text('Background', style: TextStyle(color: ColorConstants.darkTextSecondaryColor)),
                    SizedBox(height: 8.h),
                    GestureDetector(
                      onTap: () => _showColorPicker('background'),
                      child: Obx(() => Container(
                        width: 60.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: controller.backgroundColor.value != null
                              ? Color(int.parse(controller.backgroundColor.value!.replaceFirst('#', '0xFF')))
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: ColorConstants.darkBorderColor),
                        ),
                        child: controller.backgroundColor.value == null
                            ? Icon(Icons.block, color: ColorConstants.darkTextSecondaryColor)
                            : null,
                      )),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEffectsSection() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Effects'),
          SizedBox(height: 12.h),
          
          // Shadow
          Obx(() => SwitchListTile(
            title: Text('Shadow', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
            value: controller.hasShadow.value,
            activeColor: ColorConstants.primaryColor,
            onChanged: controller.toggleShadow,
          )),
          
          // Stroke
          Obx(() => SwitchListTile(
            title: Text('Stroke', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
            value: controller.hasStroke.value,
            activeColor: ColorConstants.primaryColor,
            onChanged: controller.toggleStroke,
          )),
          
          // Animation
          ListTile(
            title: Text('Animation', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
            trailing: Icon(Icons.arrow_forward_ios, color: ColorConstants.darkTextSecondaryColor),
            onTap: _showAnimationOptions,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
        color: ColorConstants.darkTextPrimaryColor,
      ),
    );
  }

  void _showColorPicker(String type) {
    Get.dialog(
      Dialog(
        backgroundColor: ColorConstants.darkSurfaceColor,
        child: Container(
          padding: EdgeInsets.all(20.w),
          height: 400.h,
          child: ColorPicker(
            initialColor: type == 'text' 
                ? controller.textColor.value 
                : controller.backgroundColor.value ?? '#FFFFFF',
            onColorChanged: (color) {
              if (type == 'text') {
                controller.setTextColor(color);
              } else {
                controller.setBackgroundColor(color);
              }
              Get.back();
            },
          ),
        ),
      ),
    );
  }

  void _showAnimationOptions() {
    Get.bottomSheet(
      Container(
        height: 300.h,
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Text Animations', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 20.h),
            
            // Animation options
            ...['None', 'Fade In', 'Slide In', 'Bounce', 'Typewriter'].map((animation) =>
              ListTile(
                title: Text(animation),
                onTap: () {
                  controller.setAnimation(animation);
                  Get.back();
                },
              ),
            ).toList(),
          ],
        ),
      ),
    );
  }

  FontWeight _getFontWeight(String weight) {
    switch (weight) {
      case 'bold': return FontWeight.bold;
      case 'light': return FontWeight.w300;
      case 'medium': return FontWeight.w500;
      default: return FontWeight.normal;
    }
  }

  TextAlign _getTextAlign(String align) {
    switch (align) {
      case 'left': return TextAlign.left;
      case 'right': return TextAlign.right;
      case 'justify': return TextAlign.justify;
      default: return TextAlign.center;
    }
  }
}
