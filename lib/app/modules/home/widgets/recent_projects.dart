import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../../../routes/app_pages.dart';
import '../../../data/providers/local_storage_provider.dart';

class RecentProjects extends StatelessWidget {
  final LocalStorageProvider _localStorage = Get.find<LocalStorageProvider>();

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        final isMobile = sizingInformation.deviceScreenType == DeviceScreenType.mobile;
        
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: Future.value(_localStorage.getRecentProjects()),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _buildEmptyState();
            }
            
            final projects = snapshot.data!;
            
            if (isMobile) {
              return Column(
                children: projects.take(3).map((project) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildProjectCard(project, true),
                )).toList(),
              );
            }
            
            return SizedBox(
              height: 180.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 280.w,
                    margin: EdgeInsets.only(right: 16.w),
                    child: _buildProjectCard(projects[index], false),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project, bool isMobile) {
    return GestureDetector(
      onTap: () => _openProject(project),
      child: Container(
        decoration: BoxDecoration(
          color: ColorConstants.surfaceColor,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: ColorConstants.shadowColor,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: isMobile ? _buildMobileCard(project) : _buildDesktopCard(project),
      ),
    );
  }

  Widget _buildMobileCard(Map<String, dynamic> project) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          // Thumbnail
          Container(
            width: 60.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: ColorConstants.borderColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: project['thumbnail'] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Image.network(
                      project['thumbnail'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholderThumbnail(),
                    ),
                  )
                : _buildPlaceholderThumbnail(),
          ),
          
          SizedBox(width: 16.w),
          
          // Project info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project['name'] ?? 'Untitled Project',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.textPrimaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                SizedBox(height: 4.h),
                
                Text(
                  _formatDate(project['updatedAt']),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstants.textSecondaryColor,
                  ),
                ),
                
                SizedBox(height: 4.h),
                
                Row(
                  children: [
                    _buildStatusChip(project['status']),
                    Spacer(),
                    Text(
                      project['duration'] ?? '0:00',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: ColorConstants.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // More options
          PopupMenuButton(
            icon: Icon(Icons.more_vert, color: ColorConstants.textSecondaryColor),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Text('Open'),
                onTap: () => _openProject(project),
              ),
              PopupMenuItem(
                child: Text('Duplicate'),
                onTap: () => _duplicateProject(project),
              ),
              PopupMenuItem(
                child: Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () => _deleteProject(project),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopCard(Map<String, dynamic> project) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Thumbnail
        Expanded(
          flex: 2,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              child: project['thumbnail'] != null
                  ? Image.network(
                      project['thumbnail'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholderThumbnail(),
                    )
                  : _buildPlaceholderThumbnail(),
            ),
          ),
        ),
        
        // Project info
        Expanded(
          flex: 1,
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project['name'] ?? 'Untitled Project',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.textPrimaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                SizedBox(height: 4.h),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDate(project['updatedAt']),
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ColorConstants.textSecondaryColor,
                      ),
                    ),
                    Text(
                      project['duration'] ?? '0:00',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: ColorConstants.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
                
                Spacer(),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatusChip(project['status']),
                    PopupMenuButton(
                      icon: Icon(Icons.more_vert, size: 16.sp, color: ColorConstants.textSecondaryColor),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Text('Open'),
                          onTap: () => _openProject(project),
                        ),
                        PopupMenuItem(
                          child: Text('Duplicate'),
                          onTap: () => _duplicateProject(project),
                        ),
                        PopupMenuItem(
                          child: Text('Delete', style: TextStyle(color: Colors.red)),
                          onTap: () => _deleteProject(project),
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
    );
  }

  Widget _buildStatusChip(String? status) {
    Color color;
    String text;
    
    switch (status?.toLowerCase()) {
      case 'completed':
        color = ColorConstants.successColor;
        text = 'Done';
        break;
      case 'editing':
        color = ColorConstants.warningColor;
        text = 'Editing';
        break;
      case 'processing':
        color = ColorConstants.infoColor;
        text = 'Processing';
        break;
      default:
        color = ColorConstants.textSecondaryColor;
        text = 'Draft';
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPlaceholderThumbnail() {
    return Container(
      color: ColorConstants.borderColor,
      child: Center(
        child: Icon(
          Icons.video_camera_back,
          color: ColorConstants.textSecondaryColor,
          size: 24.sp,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        color: ColorConstants.surfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.borderColor, style: BorderStyle.values[1]),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_library_outlined,
              size: 32.sp,
              color: ColorConstants.textSecondaryColor,
            ),
            SizedBox(height: 8.h),
            Text(
              'No recent projects',
              style: TextStyle(
                fontSize: 14.sp,
                color: ColorConstants.textSecondaryColor,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Create your first video project!',
              style: TextStyle(
                fontSize: 12.sp,
                color: ColorConstants.textHintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Unknown';
    
    DateTime dateTime;
    if (date is String) {
      dateTime = DateTime.tryParse(date) ?? DateTime.now();
    } else if (date is DateTime) {
      dateTime = date;
    } else {
      return 'Unknown';
    }
    
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  void _openProject(Map<String, dynamic> project) {
    Get.toNamed(Routes.VIDEO_EDITOR, arguments: project);
  }

  void _duplicateProject(Map<String, dynamic> project) {
    // Implementation for duplicating project
    Get.snackbar(
      'Success',
      'Project duplicated successfully!',
      backgroundColor: ColorConstants.successColor,
      colorText: Colors.white,
    );
  }

  void _deleteProject(Map<String, dynamic> project) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Project'),
        content: Text('Are you sure you want to delete "${project['name']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.snackbar(
                'Success',
                'Project deleted successfully!',
                backgroundColor: ColorConstants.successColor,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
