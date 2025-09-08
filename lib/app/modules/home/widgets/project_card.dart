import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../data/models/video_project_model.dart';
import '../../../utils/constants/color_constants.dart';

class ProjectCard extends StatelessWidget {
  final VideoProjectModel project;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  const ProjectCard({
    Key? key,
    required this.project,
    required this.onTap,
    required this.onDelete,
    required this.onDuplicate,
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
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Thumbnail
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: ColorConstants.backgroundColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: project.thumbnailUrl?.isNotEmpty == true
                          ? Image.network(
                              project.thumbnailUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            )
                          : Icon(
                              Icons.videocam,
                              size: 48.sp,
                              color: ColorConstants.textSecondaryColor,
                            ),
                    ),
                    
                    // Status Badge
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          project.status.capitalize!,
                          style: TextStyle(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    
                    // Play Overlay
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 24.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Project Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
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
                      _formatDate(project.updatedAt),
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ColorConstants.textSecondaryColor,
                      ),
                    ),
                    
                    Spacer(),
                    
                    Row(
                      children: [
                        _buildInfoChip(Icons.timer, '${project.totalDuration.toInt()}s'),
                        SizedBox(width: 8.w),
                        _buildInfoChip(Icons.layers, '${project.layers.length}'),
                        
                        Spacer(),
                        
                        PopupMenuButton(
                          icon: Icon(
                            Icons.more_vert,
                            color: ColorConstants.textSecondaryColor,
                            size: 16.sp,
                          ),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 16.sp),
                                  SizedBox(width: 8.w),
                                  Text('Edit'),
                                ],
                              ),
                              onTap: onTap,
                            ),
                            PopupMenuItem(
                              child: Row(
                                children: [
                                  Icon(Icons.copy, size: 16.sp),
                                  SizedBox(width: 8.w),
                                  Text('Duplicate'),
                                ],
                              ),
                              onTap: onDuplicate,
                            ),
                            PopupMenuItem(
                              child: Row(
                                children: [
                                  Icon(Icons.delete, size: 16.sp, color: Colors.red),
                                  SizedBox(width: 8.w),
                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                              onTap: onDelete,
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

  Color _getStatusColor() {
    switch (project.status.toLowerCase()) {
      case 'completed':
        return ColorConstants.successColor;
      case 'in_progress':
        return ColorConstants.warningColor;
      case 'draft':
        return ColorConstants.infoColor;
      case 'failed':
        return ColorConstants.errorColor;
      default:
        return ColorConstants.textSecondaryColor;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
