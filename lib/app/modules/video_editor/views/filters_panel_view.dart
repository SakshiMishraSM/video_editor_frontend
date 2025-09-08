import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/filters_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/filters_grid.dart';
import '../widgets/slider_controls.dart';

class FiltersPanelView extends GetView<FiltersController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildCategoryTabs(),
          Expanded(child: _buildFiltersContent()),
          _buildFilterControls(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Filters'),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        IconButton(
          onPressed: controller.clearAllFilters,
          icon: Icon(Icons.filter_none),
          tooltip: 'Clear All Filters',
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 50.h,
      color: ColorConstants.darkSurfaceColor,
      child: Obx(() => ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        itemCount: controller.categories.length,
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          final isSelected = controller.currentCategory.value == category;
          
          return GestureDetector(
            onTap: () => controller.setCategory(category),
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected ? ColorConstants.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected ? ColorConstants.primaryColor : ColorConstants.darkBorderColor,
                ),
              ),
              child: Center(
                child: Text(
                  category.capitalize!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : ColorConstants.darkTextSecondaryColor,
                    fontSize: 14.sp,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      )),
    );
  }

  Widget _buildFiltersContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }
      
      if (controller.filteredFilters.isEmpty) {
        return _buildEmptyState();
      }
      
      return FiltersGrid(filters: controller.filteredFilters);
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.filter_vintage,
            size: 64.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No filters in this category',
            style: TextStyle(
              color: ColorConstants.darkTextSecondaryColor,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterControls() {
    return Obx(() {
      final selectedFilter = controller.selectedFilter.value;
      if (selectedFilter == null) {
        return SizedBox.shrink();
      }
      
      return Container(
        height: 250.h,
        color: ColorConstants.darkSurfaceColor,
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedFilter.name,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: ColorConstants.darkTextPrimaryColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.removeFilter(selectedFilter.id),
                    icon: Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
              
              SizedBox(height: 16.h),
              
              // Filter Intensity
              SliderControls(
                label: 'Intensity',
                value: selectedFilter.intensity,
                min: 0.0,
                max: 2.0,
                onChanged: (value) => controller.updateFilterIntensity(selectedFilter.id, value),
                displayValue: '${(selectedFilter.intensity * 100).toInt()}%',
              ),
              
              SizedBox(height: 16.h),
              
              // Color Adjustments
              _buildColorAdjustments(selectedFilter),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildColorAdjustments(filter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Color Adjustments',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: ColorConstants.darkTextPrimaryColor,
          ),
        ),
        SizedBox(height: 12.h),
        
        // Brightness
        SliderControls(
          label: 'Brightness',
          value: filter.adjustments['brightness'] ?? 0.0,
          min: -1.0,
          max: 1.0,
          onChanged: (value) => controller.updateFilterAdjustment(filter.id, 'brightness', value),
          displayValue: '${(filter.adjustments['brightness'] ?? 0.0).toStringAsFixed(2)}',
        ),
        
        SizedBox(height: 12.h),
        
        // Contrast
        SliderControls(
          label: 'Contrast',
          value: filter.adjustments['contrast'] ?? 0.0,
          min: -1.0,
          max: 1.0,
          onChanged: (value) => controller.updateFilterAdjustment(filter.id, 'contrast', value),
          displayValue: '${(filter.adjustments['contrast'] ?? 0.0).toStringAsFixed(2)}',
        ),
        
        SizedBox(height: 12.h),
        
        // Saturation
        SliderControls(
          label: 'Saturation',
          value: filter.adjustments['saturation'] ?? 0.0,
          min: -1.0,
          max: 1.0,
          onChanged: (value) => controller.updateFilterAdjustment(filter.id, 'saturation', value),
          displayValue: '${(filter.adjustments['saturation'] ?? 0.0).toStringAsFixed(2)}',
        ),
        
        SizedBox(height: 12.h),
        
        // Temperature
        SliderControls(
          label: 'Temperature',
          value: filter.adjustments['temperature'] ?? 0.0,
          min: -1.0,
          max: 1.0,
          onChanged: (value) => controller.updateFilterAdjustment(filter.id, 'temperature', value),
          displayValue: '${(filter.adjustments['temperature'] ?? 0.0).toStringAsFixed(2)}',
        ),
      ],
    );
  }
}
