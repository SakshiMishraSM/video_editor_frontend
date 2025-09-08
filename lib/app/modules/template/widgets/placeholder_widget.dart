import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/constants/color_constants.dart';

class PlaceholderWidget extends StatelessWidget {
  final String placeholderType;
  final String placeholderText;
  final VoidCallback? onTap;
  final bool isEditable;

  const PlaceholderWidget({
    Key? key,
    required this.placeholderType,
    required this.placeholderText,
    this.onTap,
    this.isEditable = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: ColorConstants.primaryColor.withOpacity(0.5),
            style: BorderStyle.values[1], // Dashed border effect
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPlaceholderIcon(),
              size: 48.sp,
              color: ColorConstants.primaryColor,
            ),
            
            SizedBox(height: 12.h),
            
            Text(
              _getPlaceholderTitle(),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: ColorConstants.primaryColor,
              ),
            ),
            
            SizedBox(height: 8.h),
            
            Text(
              placeholderText,
              style: TextStyle(
                fontSize: 12.sp,
                color: ColorConstants.darkTextSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (isEditable) ...[
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: ColorConstants.primaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  'Click to Replace',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getPlaceholderIcon() {
    switch (placeholderType.toLowerCase()) {
      case 'image':
        return Icons.image_outlined;
      case 'video':
        return Icons.videocam_outlined;
      case 'audio':
        return Icons.audiotrack_outlined;
      case 'text':
        return Icons.text_fields_outlined;
      case 'logo':
        return Icons.business_outlined;
      case 'sticker':
        return Icons.emoji_emotions_outlined;
      default:
        return Icons.add_box_outlined;
    }
  }

  String _getPlaceholderTitle() {
    switch (placeholderType.toLowerCase()) {
      case 'image':
        return 'Image Placeholder';
      case 'video':
        return 'Video Placeholder';
      case 'audio':
        return 'Audio Placeholder';
      case 'text':
        return 'Text Placeholder';
      case 'logo':
        return 'Logo Placeholder';
      case 'sticker':
        return 'Sticker Placeholder';
      default:
        return 'Media Placeholder';
    }
  }
}
