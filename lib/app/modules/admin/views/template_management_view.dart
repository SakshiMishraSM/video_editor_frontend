import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/admin/template_management_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/admin_sidebar.dart';

class TemplateManagementView extends GetView<TemplateManagementController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      body: Row(
        children: [
          AdminSidebar(currentRoute: '/admin/template-management'),
          Expanded(child: _buildTemplateManagementContent()),
        ],
      ),
    );
  }

  Widget _buildTemplateManagementContent() {
    return Column(
      children: [
        _buildHeader(),
        _buildFilterBar(),
        Expanded(child: _buildTemplateGrid()),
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
                'Template Management',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants.darkTextPrimaryColor,
                ),
              ),
              Text(
                'Manage and organize video templates',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              ),
            ],
          ),
          Spacer(),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed('/admin/template-creator'),
            icon: Icon(Icons.add),
            label: Text('Create Template'),
          ),
          SizedBox(width: 12.w),
          IconButton(
            onPressed: controller.refreshTemplates,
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
          // Search
          Expanded(
            flex: 2,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search templates...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onChanged: controller.setSearchQuery,
            ),
          ),
          
          SizedBox(width: 16.w),
          
          // Category Filter
          Expanded(
            child: Obx(() => DropdownButton<String>(
              value: controller.selectedCategory.value,
              isExpanded: true,
              dropdownColor: ColorConstants.darkSurfaceColor,
              style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
              items: controller.categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category.capitalize!),
                );
              }).toList(),
              onChanged: (category) {
                if (category != null) controller.setCategory(category);
              },
            )),
          ),
          
          SizedBox(width: 16.w),
          
          // Sort Options
          Expanded(
            child: DropdownButton<String>(
              value: 'name',
              isExpanded: true,
              dropdownColor: ColorConstants.darkSurfaceColor,
              style: TextStyle(color: ColorConstants.darkTextPrimaryColor),
              items: ['name', 'created', 'usage', 'category'].map((sort) {
                return DropdownMenuItem(
                  value: sort,
                  child: Text('Sort by ${sort.capitalize}'),
                );
              }).toList(),
              onChanged: (sort) {
                if (sort != null) controller.setSortBy(sort);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateGrid() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }

      if (controller.filteredTemplates.isEmpty) {
        return _buildEmptyState();
      }

      return GridView.builder(
        padding: EdgeInsets.all(20.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 0.75,
        ),
        itemCount: controller.filteredTemplates.length,
        itemBuilder: (context, index) {
          final template = controller.filteredTemplates[index];
          return _buildTemplateCard(template);
        },
      );
    });
  }

  Widget _buildTemplateCard(template) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstants.darkSurfaceColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorConstants.darkBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Template Thumbnail
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: ColorConstants.darkBackgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              ),
              child: Center(
                child: Icon(
                  Icons.video_library,
                  size: 48.sp,
                  color: ColorConstants.darkTextSecondaryColor,
                ),
              ),
            ),
          ),
          
          // Template Info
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
                      color: ColorConstants.darkTextPrimaryColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  SizedBox(height: 4.h),
                  
                  Text(
                    template.category.capitalize!,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: ColorConstants.darkTextSecondaryColor,
                    ),
                  ),
                  
                  Spacer(),
                  
                  Row(
                    children: [
                      Icon(Icons.download, size: 12.sp, color: ColorConstants.darkTextSecondaryColor),
                      SizedBox(width: 4.w),
                      Text(
                        '${template.usage.downloads}',
                        style: TextStyle(fontSize: 10.sp, color: ColorConstants.darkTextSecondaryColor),
                      ),
                      
                      Spacer(),
                      
                      PopupMenuButton(
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            child: Text('Edit'),
                            onTap: () => _editTemplate(template),
                          ),
                          PopupMenuItem(
                            child: Text(template.isPublic ? 'Make Private' : 'Make Public'),
                            onTap: () => controller.toggleTemplateStatus(template.id, !template.isPublic),
                          ),
                          PopupMenuItem(
                            child: Text(template.isFeatured ? 'Remove Featured' : 'Make Featured'),
                            onTap: () => controller.featuredTemplate(template.id, !template.isFeatured),
                          ),
                          PopupMenuItem(
                            child: Text('Delete', style: TextStyle(color: Colors.red)),
                            onTap: () => _deleteTemplate(template),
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
            'No templates found',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Create your first template to get started',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.darkTextHintColor,
            ),
          ),
          SizedBox(height: 24.h),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed('/admin/template-creator'),
            icon: Icon(Icons.add),
            label: Text('Create Template'),
          ),
        ],
      ),
    );
  }

  void _editTemplate(template) {
    Get.toNamed('/admin/template-creator', arguments: template);
  }

  void _deleteTemplate(template) {
    Get.dialog(
      AlertDialog(
        title: Text('Delete Template'),
        content: Text('Are you sure you want to delete "${template.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteTemplate(template.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
