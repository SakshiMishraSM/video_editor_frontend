import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/text_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';

class TextTools extends StatelessWidget {
  final TextEditorController controller = Get.find<TextEditorController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(top: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Column(
        children: [
          _buildFontSizeSlider(),
          SizedBox(height: 16.h),
          _buildColorPicker(),
          SizedBox(height: 16.h),
          _buildFontWeightButtons(),
          SizedBox(height: 16.h),
          _buildAlignmentButtons(),
        ],
      ),
    );
  }

  Widget _buildFontSizeSlider() {
    return Row(
      children: [
        Text('Size: ', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
        Expanded(
          child: Obx(() => Slider(
            value: controller.fontSize.value,
            min: 12,
            max: 72,
            divisions: 60,
            label: controller.fontSize.value.round().toString(),
            onChanged: controller.setFontSize,
          )),
        ),
        Obx(() => Text(
          '${controller.fontSize.value.round()}px',
          style: TextStyle(color: ColorConstants.darkTextSecondaryColor),
        )),
      ],
    );
  }

  Widget _buildColorPicker() {
    final colors = [
      Colors.white, Colors.black, Colors.red, Colors.blue,
      Colors.green, Colors.yellow, Colors.purple, Colors.orange,
    ];

    return Row(
      children: [
        Text('Color: ', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
        Expanded(
          child: Wrap(
            spacing: 8.w,
            children: colors.map((color) => GestureDetector(
              onTap: () => controller.setTextColor(color),
              child: Obx(() => Container(
                width: 32.w,
                height: 32.h,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: controller.textColor.value == color
                      ? Border.all(color: ColorConstants.primaryColor, width: 3)
                      : Border.all(color: Colors.grey),
                ),
              )),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFontWeightButtons() {
    return Row(
      children: [
        Text('Style: ', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
        Obx(() => ToggleButtons(
          isSelected: [
            controller.fontWeight.value == FontWeight.normal,
            controller.fontWeight.value == FontWeight.bold,
          ],
          onPressed: (index) {
            controller.setFontWeight(index == 0 ? FontWeight.normal : FontWeight.bold);
          },
          children: [
            Padding(padding: EdgeInsets.symmetric(horizontal: 16.w), child: Text('Normal')),
            Padding(padding: EdgeInsets.symmetric(horizontal: 16.w), child: Text('Bold')),
          ],
        )),
      ],
    );
  }

  Widget _buildAlignmentButtons() {
    return Row(
      children: [
        Text('Align: ', style: TextStyle(color: ColorConstants.darkTextPrimaryColor)),
        Obx(() => ToggleButtons(
          isSelected: [
            controller.textAlign.value == TextAlign.left,
            controller.textAlign.value == TextAlign.center,
            controller.textAlign.value == TextAlign.right,
          ],
          onPressed: (index) {
            final alignments = [TextAlign.left, TextAlign.center, TextAlign.right];
            controller.setTextAlign(alignments[index]);
          },
          children: [
            Icon(Icons.format_align_left),
            Icon(Icons.format_align_center),
            Icon(Icons.format_align_right),
          ],
        )),
      ],
    );
  }
}
