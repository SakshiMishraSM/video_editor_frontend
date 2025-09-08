import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/layer_model.dart';
import '../../../controllers/video_editor/layer_controller.dart';
import '../../../utils/constants/color_constants.dart';
import 'slider_controls.dart';
import 'color_picker.dart';

class PropertyPanel extends StatelessWidget {
  final LayerModel layer;

  const PropertyPanel({
    Key? key,
    required this.layer,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LayerController>();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 20.h),
          _buildTransformSection(controller),
          SizedBox(height: 20.h),
          _buildAppearanceSection(controller),
          SizedBox(height: 20.h),
          _buildLayerTypeSpecificProperties(controller),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Row(
        children: [
          _buildLayerIcon(),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  layer.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                ),
                Text(
                  layer.type.name.capitalize!,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: layer.visible,
            activeColor: ColorConstants.primaryColor,
            onChanged: (value) {
              // controller.toggleLayerVisibility(layer.id, value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLayerIcon() {
    IconData icon;
    Color color;

    switch (layer.type) {
      case LayerType.video:
        icon = Icons.videocam;
        color = ColorConstants.layerVideoColor;
        break;
      case LayerType.audio:
        icon = Icons.audiotrack;
        color = ColorConstants.layerAudioColor;
        break;
      case LayerType.image:
        icon = Icons.image;
        color = ColorConstants.layerImageColor;
        break;
      case LayerType.text:
        icon = Icons.text_fields;
        color = ColorConstants.layerTextColor;
        break;
      case LayerType.sticker:
        icon = Icons.emoji_emotions;
        color = ColorConstants.layerEffectColor;
        break;
      default:
        icon = Icons.layers;
        color = ColorConstants.darkTextSecondaryColor;
    }

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(icon, color: color, size: 24.sp),
    );
  }

  Widget _buildTransformSection(LayerController controller) {
    return _buildPropertySection(
      title: 'Transform',
      icon: Icons.transform,
      children: [
        Row(
          children: [
            Expanded(
              child: SliderControls(
                label: 'X Position',
                value: layer.transform.x,
                min: -500,
                max: 500,
                onChanged: (value) {
                  // controller.updateLayerTransform(layer.id, x: value);
                },
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: SliderControls(
                label: 'Y Position',
                value: layer.transform.y,
                min: -500,
                max: 500,
                onChanged: (value) {
                  // controller.updateLayerTransform(layer.id, y: value);
                },
              ),
            ),
          ],
        ),
        
        SizedBox(height: 16.h),
        
        Row(
          children: [
            Expanded(
              child: SliderControls(
                label: 'Width',
                value: layer.transform.width,
                min: 10,
                max: 1000,
                onChanged: (value) {
                  // controller.updateLayerTransform(layer.id, width: value);
                },
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: SliderControls(
                label: 'Height',
                value: layer.transform.height,
                min: 10,
                max: 1000,
                onChanged: (value) {
                  // controller.updateLayerTransform(layer.id, height: value);
                },
              ),
            ),
          ],
        ),
        
        SizedBox(height: 16.h),
        
        SliderControls(
          label: 'Rotation',
          value: layer.transform.rotation,
          min: -180,
          max: 180,
          displayValue: '${layer.transform.rotation.toInt()}°',
          onChanged: (value) {
            // controller.updateLayerTransform(layer.id, rotation: value);
          },
        ),
        
        SizedBox(height: 16.h),
        
        Row(
          children: [
            Expanded(
              child: SliderControls(
                label: 'Scale X',
                value: layer.transform.scaleX,
                min: 0.1,
                max: 3.0,
                displayValue: '${(layer.transform.scaleX * 100).toInt()}%',
                onChanged: (value) {
                  // controller.updateLayerTransform(layer.id, scaleX: value);
                },
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: SliderControls(
                label: 'Scale Y',
                value: layer.transform.scaleY,
                min: 0.1,
                max: 3.0,
                displayValue: '${(layer.transform.scaleY * 100).toInt()}%',
                onChanged: (value) {
                  // controller.updateLayerTransform(layer.id, scaleY: value);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppearanceSection(LayerController controller) {
    return _buildPropertySection(
      title: 'Appearance',
      icon: Icons.palette,
      children: [
        SliderControls(
          label: 'Opacity',
          value: layer.opacity,
          min: 0.0,
          max: 1.0,
          displayValue: '${(layer.opacity * 100).toInt()}%',
          onChanged: (value) {
            // controller.updateLayerOpacity(layer.id, value);
          },
        ),
        
        SizedBox(height: 16.h),
        
        // Blend Mode
        _buildDropdownProperty(
          label: 'Blend Mode',
          value: 'Normal', // layer.blendMode
          options: ['Normal', 'Multiply', 'Screen', 'Overlay', 'Darken', 'Lighten'],
          onChanged: (value) {
            // controller.updateLayerBlendMode(layer.id, value);
          },
        ),
      ],
    );
  }

  Widget _buildLayerTypeSpecificProperties(LayerController controller) {
    switch (layer.type) {
      case LayerType.text:
        return _buildTextProperties(controller);
      case LayerType.image:
      case LayerType.video:
        return _buildMediaProperties(controller);
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildTextProperties(LayerController controller) {
    return _buildPropertySection(
      title: 'Text Properties',
      icon: Icons.text_format,
      children: [
        // Font Size
        SliderControls(
          label: 'Font Size',
          value: layer.properties.fontSize ?? 24,
          min: 8,
          max: 100,
          displayValue: '${(layer.properties.fontSize ?? 24).toInt()}px',
          onChanged: (value) {
            // controller.updateTextProperty(layer.id, 'fontSize', value);
          },
        ),
        
        SizedBox(height: 16.h),
        
        // Font Family
        _buildDropdownProperty(
          label: 'Font Family',
          value: layer.properties.fontFamily ?? 'Roboto',
          options: ['Roboto', 'Arial', 'Helvetica', 'Times New Roman', 'Georgia'],
          onChanged: (value) {
            // controller.updateTextProperty(layer.id, 'fontFamily', value);
          },
        ),
        
        SizedBox(height: 16.h),
        
        // Text Color
        _buildColorProperty(
          label: 'Text Color',
          color: layer.properties.color ?? '#FFFFFF',
          onChanged: (color) {
            // controller.updateTextProperty(layer.id, 'color', color);
          },
        ),
      ],
    );
  }

  Widget _buildMediaProperties(LayerController controller) {
    return _buildPropertySection(
      title: 'Media Properties',
      icon: Icons.tune,
      children: [
        SliderControls(
          label: 'Brightness',
          value: 0.0, // layer.properties.brightness ?? 0.0
          min: -1.0,
          max: 1.0,
          onChanged: (value) {
            // controller.updateMediaProperty(layer.id, 'brightness', value);
          },
        ),
        
        SizedBox(height: 16.h),
        
        SliderControls(
          label: 'Contrast',
          value: 0.0, // layer.properties.contrast ?? 0.0
          min: -1.0,
          max: 1.0,
          onChanged: (value) {
            // controller.updateMediaProperty(layer.id, 'contrast', value);
          },
        ),
        
        SizedBox(height: 16.h),
        
        SliderControls(
          label: 'Saturation',
          value: 0.0, // layer.properties.saturation ?? 0.0
          min: -1.0,
          max: 1.0,
          onChanged: (value) {
            // controller.updateMediaProperty(layer.id, 'saturation', value);
          },
        ),
      ],
    );
  }

  Widget _buildPropertySection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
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
          Row(
            children: [
              Icon(icon, color: ColorConstants.primaryColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.darkTextPrimaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDropdownProperty({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: ColorConstants.darkBackgroundColor,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: ColorConstants.darkBorderColor),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: ColorConstants.darkSurfaceColor,
            style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
            underline: SizedBox.shrink(),
            items: options.map((option) {
              return DropdownMenuItem(value: option, child: Text(option));
            }).toList(),
            onChanged: (newValue) {
              if (newValue != null) onChanged(newValue);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildColorProperty({
    required String label,
    required String color,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: () => _showColorPicker(color, onChanged),
          child: Container(
            width: double.infinity,
            height: 40.h,
            decoration: BoxDecoration(
              color: _hexToColor(color),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: ColorConstants.darkBorderColor),
            ),
            child: Center(
              child: Text(
                color,
                style: TextStyle(
                  color: _getContrastColor(_hexToColor(color)),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showColorPicker(String initialColor, ValueChanged<String> onChanged) {
    Get.dialog(
      Dialog(
        backgroundColor: ColorConstants.darkSurfaceColor,
        child: Container(
          padding: EdgeInsets.all(20.w),
          height: 500.h,
          child: ColorPicker(
            initialColor: initialColor,
            onColorChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Color _hexToColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.white;
    }
  }

  Color _getContrastColor(Color color) {
    return color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }
}
