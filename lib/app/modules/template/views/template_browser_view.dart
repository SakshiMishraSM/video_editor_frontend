import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/template/template_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/template_card.dart';

class TemplateBrowserView extends GetView<TemplateController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Browse Templates'),
        actions: [
          IconButton(
            onPressed: _showSearchDialog,
            icon: Icon(Icons.search),
          ),
          IconButton(
            onPressed: _showFilterDialog,
            icon: Icon(Icons.filter_list),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryTabs(),
          _buildFilterChips(),
          Expanded(child: _buildTemplateGrid()),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final categories = [
      'All',
      'Marketing',
      'Social Media',
      'Business',
      'Education',
      'Entertainment'
    ];

    return Container(
      height: 50.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = controller.selectedCategory.value == category.toLowerCase();
          
          return GestureDetector(
            onTap: () => controller.setCategory(category.toLowerCase()),
            child: Container(
              margin: EdgeInsets.only(right: 12.w, top: 8.h, bottom: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected ? ColorConstants.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected ? ColorConstants.primaryColor : ColorConstants.borderColor,
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  color: isSelected ? Colors.white : ColorConstants.textSecondaryColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 40.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        if (controller.activeFilters.isEmpty) {
          return SizedBox.shrink();
        }
        
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: controller.activeFilters.length,
          itemBuilder: (context, index) {
            final filter = controller.activeFilters[index];
            return Container(
              margin: EdgeInsets.only(right: 8.w),
              child: Chip(
                label: Text(filter),
                onDeleted: () => controller.removeFilter(filter),
                deleteIcon: Icon(Icons.close, size: 16.sp),
              ),
            );
          },
        );
      }),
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
        padding: EdgeInsets.all(16.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _getCrossAxisCount(),
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 0.7,
        ),
        itemCount: controller.filteredTemplates.length,
        itemBuilder: (context, index) {
          final template = controller.filteredTemplates[index];
          return TemplateCard(
            template: template,
            onTap: () => _previewTemplate(template),
          );
        },
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.video_library_outlined,
            size: 64.sp,
            color: ColorConstants.textSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No templates found',
            style: TextStyle(
              fontSize: 18.sp,
              color: ColorConstants.textSecondaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try adjusting your filters or search terms',
            style: TextStyle(
              fontSize: 14.sp,
              color: ColorConstants.textHintColor,
            ),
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

  void _showSearchDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Search Templates'),
        content: TextField(
          decoration: InputDecoration(
            hintText: 'Enter search terms...',
            border: OutlineInputBorder(),
          ),
          onChanged: controller.setSearchQuery,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: ColorConstants.surfaceColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Templates',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20.h),
            
            // Duration filter
            Text('Duration'),
            // Add filter options
            
            SizedBox(height: 20.h),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.clearFilters();
                      Get.back();
                    },
                    child: Text('Clear All'),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    child: Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _previewTemplate(template) {
    Get.toNamed('/template-preview', arguments: template);
  }
}
