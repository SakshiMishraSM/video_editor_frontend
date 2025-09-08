import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/filter_model.dart';
import '../../../controllers/video_editor/filters_controller.dart';
import '../../../utils/constants/color_constants.dart';

class FiltersGrid extends GetView<FiltersController> {
  final List<FilterModel> filters;

  const FiltersGrid({
    Key? key,
    required this.filters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (filters.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.85,
      ),
      itemCount: filters.length,
      itemBuilder: (context, index) {
        return _FilterItem(filter: filters[index]);
      },
    );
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
            'No filters available',
            style: TextStyle(
              fontSize: 16.sp,
              color: ColorConstants.darkTextSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterItem extends StatelessWidget {
  final FilterModel filter;

  const _FilterItem({
    Key? key,
    required this.filter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FiltersController>();
    
    return Obx(() {
      final isSelected = controller.selectedFilter.value?.id == filter.id;
      
      return GestureDetector(
        onTap: () => controller.selectFilter(filter),
        child: Container(
          decoration: BoxDecoration(
            color: ColorConstants.darkSurfaceColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected 
                  ? ColorConstants.primaryColor 
                  : ColorConstants.darkBorderColor,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected ? [
              BoxShadow(
                color: ColorConstants.primaryColor.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ] : null,
          ),
          child: Column(
            children: [
              // Filter thumbnail with preview
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                    child: Stack(
                      children: [
                        _buildFilterThumbnail(),
                        
                        // Intensity indicator
                        if (isSelected && filter.intensity > 0)
                          Positioned(
                            top: 4.h,
                            right: 4.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: ColorConstants.primaryColor,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                '${(filter.intensity * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Filter info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Column(
                    children: [
                      Text(
                        filter.name,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: ColorConstants.darkTextPrimaryColor,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      SizedBox(height: 4.h),
                      
                      Text(
                        filter.category.capitalize!,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: ColorConstants.darkTextSecondaryColor,
                        ),
                      ),
                      
                      Spacer(),
                      
                      // Apply/Remove button
                      SizedBox(
                        width: double.infinity,
                        height: 24.h,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isSelected) {
                              controller.removeFilter(filter.id);
                            } else {
                              controller.applyFilter(filter);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected 
                                ? Colors.red 
                                : ColorConstants.primaryColor,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                          child: Text(
                            isSelected ? 'Remove' : 'Apply',
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildFilterThumbnail() {
    if (filter.thumbnailUrl.isNotEmpty) {
      return Image.network(
        filter.thumbnailUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildDefaultThumbnail(),
      );
    }
    
    return _buildDefaultThumbnail();
  }

  Widget _buildDefaultThumbnail() {
    return Container(
      decoration: BoxDecoration(
        gradient: _getCategoryGradient(filter.category),
      ),
      child: Center(
        child: Icon(
          _getCategoryIcon(filter.category),
          size: 32.sp,
          color: Colors.white,
        ),
      ),
    );
  }

  LinearGradient _getCategoryGradient(String category) {
    switch (category.toLowerCase()) {
      case 'cinematic':
        return LinearGradient(
          colors: [Colors.indigo, Colors.purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'vintage':
        return LinearGradient(
          colors: [Colors.brown, Colors.orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'blackwhite':
        return LinearGradient(
          colors: [Colors.black, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'temperature':
        return LinearGradient(
          colors: [Colors.blue, Colors.red],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'creative':
        return LinearGradient(
          colors: [Colors.pink, Colors.cyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'nature':
        return LinearGradient(
          colors: [Colors.green, Colors.teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return LinearGradient(
          colors: [ColorConstants.primaryColor, Colors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'cinematic':
        return Icons.movie_filter;
      case 'vintage':
        return Icons.filter_vintage;
      case 'blackwhite':
        return Icons.filter_b_and_w;
      case 'temperature':
        return Icons.thermostat;
      case 'creative':
        return Icons.palette;
      case 'nature':
        return Icons.nature;
      case 'portrait':
        return Icons.face;
      default:
        return Icons.photo_filter;
    }
  }
}
