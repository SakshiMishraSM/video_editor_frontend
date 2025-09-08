import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/video_editor_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/project_card.dart';

class ProjectsView extends GetView<VideoEditorController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Projects'),
        actions: [
          IconButton(
            onPressed: _refreshProjects,
            icon: Icon(Icons.refresh),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.sort),
                    SizedBox(width: 8.w),
                    Text('Sort by Name'),
                  ],
                ),
                onTap: () => _sortProjects('name'),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    Icon(Icons.access_time),
                    SizedBox(width: 8.w),
                    Text('Sort by Date'),
                  ],
                ),
                onTap: () => _sortProjects('date'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildProjectsList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed('/video-editor'),
        child: Icon(Icons.add),
        tooltip: 'New Project',
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search projects...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          filled: true,
          fillColor: ColorConstants.surfaceColor,
        ),
        onChanged: _searchProjects,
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

      return RefreshIndicator(
        onRefresh: _refreshProjects,
        child: GridView.builder(
          padding: EdgeInsets.all(16.w),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _getCrossAxisCount(),
            crossAxisSpacing: 16.w,
            mainAxisSpacing: 16.h,
            childAspectRatio: 0.75,
          ),
          itemCount: controller.projects.length,
          itemBuilder: (context, index) {
            final project = controller.projects[index];
            return ProjectCard(
              project: project,
              onTap: () => _openProject(project),
              onDelete: () => _deleteProject(project),
              onDuplicate: () => _duplicateProject(project),
            );
          },
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library,
            size: 64.sp,
            color: ColorConstants.textSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No projects yet',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: ColorConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Create your first video project',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.textHintColor,
            ),
          ),
          SizedBox(height: 24.h),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed('/video-editor'),
            icon: Icon(Icons.add),
            label: Text('Create Project'),
          ),
        ],
      ),
    );
  }

  int _getCrossAxisCount() {
    final screenWidth = Get.width;
    if (screenWidth > 1200) return 4;
    if (screenWidth > 800) return 3;
    if (screenWidth > 600) return 2;
    return 1;
  }

  Future<void> _refreshProjects() async {
    await controller.loadProjects();
  }

  void _searchProjects(String query) {
    // Implement search functionality
  }

  void _sortProjects(String criteria) {
    // Implement sort functionality
  }

  void _openProject(project) {
    Get.toNamed('/video-editor', arguments: project);
  }

  void _deleteProject(project) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Project'),
        content: Text('Are you sure you want to delete "${project.name}"?'),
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

  void _duplicateProject(project) {
    controller.duplicateProject(project);
  }
}
