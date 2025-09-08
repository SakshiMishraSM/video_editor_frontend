import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/layer_model.dart';
import '../../../utils/constants/color_constants.dart';

class LayerItem extends StatelessWidget {
  final LayerModel layer;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Function(bool) onVisibilityToggle;

  const LayerItem({
    Key? key,
    required this.layer,
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
    required this.onVisibilityToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
      decoration: BoxDecoration(
        color: isSelected 
            ? ColorConstants.primaryColor.withOpacity(0.2)
            : ColorConstants.timelineTrackColor,
        borderRadius: BorderRadius.circular(8.r),
        border: isSelected 
            ? Border.all(color: ColorConstants.primaryColor, width: 2)
            : Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        leading: _buildLayerIcon(),
        title: Text(
          layer.name,
          style: TextStyle(
            color: ColorConstants.darkTextPrimaryColor,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: _buildLayerSubtitle(),
        trailing: _buildLayerActions(),
        onTap: onTap,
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
      case LayerType.effect:
        icon = Icons.auto_fix_high;
        color = ColorConstants.layerEffectColor;
        break;
      default:
        icon = Icons.layers;
        color = ColorConstants.darkTextSecondaryColor;
    }

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Icon(icon, color: color, size: 20.sp),
    );
  }

  Widget _buildLayerSubtitle() {
    final duration = layer.endTime - layer.startTime;
    return Row(
      children: [
        Text(
          '${duration.toStringAsFixed(1)}s',
          style: TextStyle(
            color: ColorConstants.darkTextSecondaryColor,
            fontSize: 12.sp,
          ),
        ),
        if (layer.isPlaceholder) ...[
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: ColorConstants.primaryColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              'Placeholder',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLayerActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => onVisibilityToggle(!layer.visible),
          icon: Icon(
            layer.visible ? Icons.visibility : Icons.visibility_off,
            color: layer.visible 
                ? ColorConstants.darkTextSecondaryColor 
                : ColorConstants.errorColor,
            size: 18.sp,
          ),
          constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
          padding: EdgeInsets.zero,
        ),
        IconButton(
          onPressed: onDelete,
          icon: Icon(
            Icons.delete_outline,
            color: ColorConstants.errorColor,
            size: 18.sp,
          ),
          constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
