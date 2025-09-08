import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../data/models/slide_model.dart';
import '../../../utils/constants/color_constants.dart';

class SlideThumbnail extends StatelessWidget {
  final SlideModel slide;
  final VoidCallback onTap;
  final bool isSelected;
  final int index;

  const SlideThumbnail({
    Key? key,
    required this.slide,
    required this.onTap,
    this.isSelected = false,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120.w,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: isSelected 
              ? ColorConstants.primaryColor.withOpacity(0.1)
              : ColorConstants.darkSurfaceColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected 
                ? ColorConstants.primaryColor 
                : ColorConstants.darkBorderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Slide preview
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _getBackgroundColor(),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8.r)),
                ),
                child: Stack(
                  children: [
                    // Slide content preview
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.slideshow,
                            color: Colors.white.withOpacity(0.7),
                            size: 24.sp,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${slide.layers.length} layers',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 8.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Slide number badge
                    Positioned(
                      top: 4.h,
                      left: 4.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    
                    // Duration badge
                    Positioned(
                      top: 4.h,
                      right: 4.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          '${slide.duration.toInt()}s',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Slide info
            Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      slide.name,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: isSelected 
                            ? ColorConstants.primaryColor 
                            : ColorConstants.darkTextPrimaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(
                          Icons.layers,
                          size: 8.sp,
                          color: ColorConstants.darkTextSecondaryColor,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '${slide.layers.length} layers',
                          style: TextStyle(
                            fontSize: 8.sp,
                            color: ColorConstants.darkTextSecondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    if (slide.background.type == 'color') {
      try {
        return Color(int.parse(slide.background.value.replaceFirst('#', '0xFF')));
      } catch (e) {
        return ColorConstants.darkBackgroundColor;
      }
    }
    return ColorConstants.darkBackgroundColor;
  }
}
