import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nyota_video_editor_frontend/app/controllers/admin/template_creator_controller.dart';
import '../../../data/models/template_model.dart';
import '../../../utils/constants/color_constants.dart';

class TemplateCard extends StatelessWidget {
  final TemplateModel template;
  final VoidCallback? onTap;
  final VoidCallback? onUse;
  final VoidCallback? onPreview;

  const TemplateCard({
    Key? key,
    required this.template,
    this.onTap,
    this.onUse,
    this.onPreview,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: ColorConstants.surfaceColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: ColorConstants.borderColor),
          boxShadow: [
            BoxShadow(
              color: ColorConstants.shadowColor,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Template thumbnail
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: ColorConstants.backgroundColor,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                    ),
                    child: _buildThumbnail(),
                  ),
                  
                  // Category badge
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: _getCategoryColor().withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        template.category.capitalize!,
                        style: TextStyle(
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  
                  // Premium badge
                  if (template.isPremium)
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: ColorConstants.warningColor,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'PRO',
                          style: TextStyle(
                            fontSize: 8.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  
                  // Play overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.3),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.play_arrow,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Template info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: ColorConstants.textPrimaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    SizedBox(height: 4.h),
                    
                    Text(
                      template.description,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ColorConstants.textSecondaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    Spacer(),
                    
                    Row(
                      children: [
                        _buildInfoChip(Icons.timer, '${template.totalDuration.toInt()}s'),
                        SizedBox(width: 8.w),
                        _buildInfoChip(Icons.slideshow, '${template.slides.length}'),
                        
                        Spacer(),
                        
                        // Action buttons
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (onPreview != null)
                              GestureDetector(
                                onTap: onPreview,
                                child: Container(
                                  padding: EdgeInsets.all(4.w),
                                  decoration: BoxDecoration(
                                    color: ColorConstants.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Icon(
                                    Icons.visibility,
                                    size: 14.sp,
                                    color: ColorConstants.primaryColor,
                                  ),
                                ),
                              ),
                            
                            if (onPreview != null && onUse != null)
                              SizedBox(width: 6.w),
                              
                            if (onUse != null)
                              GestureDetector(
                                onTap: onUse,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                  decoration: BoxDecoration(
                                    color: ColorConstants.primaryColor,
                                    borderRadius: BorderRadius.circular(4.r),
                                  ),
                                  child: Text(
                                    'Use',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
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

  Widget _buildThumbnail() {
    if (template.thumbnailUrl?.isNotEmpty == true) {
      return ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
        child: Image.network(
          template.thumbnailUrl!,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildDefaultThumbnail(),
        ),
      );
    }
    
    return _buildDefaultThumbnail();
  }

  Widget _buildDefaultThumbnail() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _getCategoryColor(),
            _getCategoryColor().withOpacity(0.7),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.video_library_outlined,
          size: 48.sp,
          color: Colors.white.withOpacity(0.7),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10.sp, color: ColorConstants.textSecondaryColor),
        SizedBox(width: 2.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 9.sp,
            color: ColorConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor() {
    switch (template.category.toLowerCase()) {
      case 'marketing':
        return Colors.blue;
      case 'social-media':
        return Colors.pink;
      case 'business':
        return Colors.indigo;
      case 'education':
        return Colors.green;
      case 'entertainment':
        return Colors.purple;
      case 'wedding':
        return Colors.red;
      case 'birthday':
        return Colors.orange;
      default:
        return ColorConstants.primaryColor;
    }
  }
}
