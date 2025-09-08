import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/admin/admin_video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/admin_sidebar.dart';

class AdminVideoEditorView extends GetView<AdminVideoEditorController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      body: Row(
        children: [
          AdminSidebar(currentRoute: '/admin/video-editor'),
          Expanded(child: _buildVideoEditorContent()),
        ],
      ),
    );
  }

  Widget _buildVideoEditorContent() {
    return Column(
      children: [
        _buildHeader(),
        _buildFilterBar(),
        Expanded(child: _buildProjectsList()),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Video Projects Management',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.darkTextPrimaryColor,
                ),
              ),
              Text(
                'Manage user video projects and monitor activity',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              ),
            ],
          ),
          Spacer(),
          IconButton(
            onPressed: controller.loadProjects,
            icon: Icon(Icons.refresh, color: ColorConstants.primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        border: Border(bottom: BorderSide(color: ColorConstants.darkBorderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onChanged: controller.searchProjects,
            ),
          ),
          
          SizedBox(width: 16.w),
          
          Expanded(
            child: DropdownButton<String>(
              value: 'createdAt',
              isExpanded: true,
              dropdownColor: ColorConstants.darkSurfaceColor,
              style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
              items: ['createdAt', 'updatedAt', 'name', 'duration'].map((sort) {
                return DropdownMenuItem(
                  value: sort,
                  child: Text('Sort by ${sort.capitalize}'),
                );
              }).toList(),
              onChanged: (sort) {
                if (sort != null) controller.sortProjects(sort);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (controller.projects.isEmpty) {
        return _buildEmptyState();
      }

      return ListView.builder(
        padding: EdgeInsets.all(20.w),
        itemCount: controller.projects.length,
        itemBuilder: (context, index) {
          final project = controller.projects[index];
          return _buildProjectCard(project);
        },
      );
    });
  }

  Widget _buildProjectCard(project) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Row(
        children: [
          // Project Thumbnail
          Container(
            width: 80.w,
            height: 60.h,
            decoration: BoxDecoration(
              color: ColorConstants.darkBackgroundColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Center(
              child: Icon(
                Icons.videocam,
                color: ColorConstants.darkTextSecondaryColor,
                size: 24.sp,
              ),
            ),
          ),
          
          SizedBox(width: 16.w),
          
          // Project Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: ColorConstants.darkTextPrimaryColor,
                  ),
                ),
                
                SizedBox(height: 4.h),
                
                Text(
                  'By ${project.userId}', // Should get user name
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: ColorConstants.darkTextSecondaryColor,
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                Row(
                  children: [
                    _buildInfoChip(Icons.timer, '${project.totalDuration.toInt()}s'),
                    SizedBox(width: 12.w),
                    _buildInfoChip(Icons.layers, '${project.layers.length} layers'),
                    SizedBox(width: 12.w),
                    _buildInfoChip(Icons.calendar_today, _formatDate(project.createdAt)),
                  ],
                ),
              ],
            ),
          ),
          
          // Actions
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _viewProject(project),
                    icon: Icon(Icons.visibility, color: ColorConstants.primaryColor),
                    tooltip: 'View Project',
                  ),
                  IconButton(
                    onPressed: () => _editProject(project),
                    icon: Icon(Icons.edit, color: ColorConstants.warningColor),
                    tooltip: 'Edit Project',
                  ),
                  IconButton(
                    onPressed: () => _deleteProject(project),
                    icon: Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete Project',
                  ),
                ],
              ),
              
              SizedBox(height: 8.h),
              
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _getStatusColor(project.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  project.status.capitalize!,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: _getStatusColor(project.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12.sp, color: ColorConstants.darkTextSecondaryColor),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 64.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No video projects found',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Projects created by users will appear here',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return ColorConstants.successColor;
      case 'in_progress':
        return ColorConstants.warningColor;
      case 'draft':
        return ColorConstants.infoColor;
      case 'failed':
        return ColorConstants.errorColor;
      default:
        return ColorConstants.darkTextSecondaryColor;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _viewProject(project) {
    Get.toNamed('/video-editor', arguments: {'project': project, 'readonly': true});
  }

  void _editProject(project) {
    Get.toNamed('/video-editor', arguments: {'project': project});
  }

  void _deleteProject(project) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Project'),
        content: Text('Are you sure you want to delete "${project.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteProject(project.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
