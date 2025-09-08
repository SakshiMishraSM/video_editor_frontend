import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/effect_model.dart';
import '../../../controllers/video_editor/effects_controller.dart';
import '../../../utils/constants/color_constants.dart';

class EffectsGrid extends GetView<EffectsController> {
  final List<EffectModel> effects;

  const EffectsGrid({
    Key? key,
    required this.effects,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (effects.isEmpty) {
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
      itemCount: effects.length,
      itemBuilder: (context, index) {
        return _EffectItem(effect: effects[index]);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_fix_high,
            size: 64.sp,
            color: ColorConstants.darkTextSecondaryColor,
          ),
          SizedBox(height: 16.h),
          Text(
            'No effects available',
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

class _EffectItem extends StatelessWidget {
  final EffectModel effect;

  const _EffectItem({
    Key? key,
    required this.effect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EffectsController>();
    
    return Obx(() {
      final isSelected = controller.selectedEffect.value?.id == effect.id;
      
      return GestureDetector(
        onTap: () => controller.selectEffect(effect),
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
              // Effect thumbnail
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
                    child: _buildEffectThumbnail(),
                  ),
                ),
              ),
              
              // Effect info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Column(
                    children: [
                      Text(
                        effect.name,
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
                        effect.category.capitalize!,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: ColorConstants.darkTextSecondaryColor,
                        ),
                      ),
                      
                      Spacer(),
                      
                      // Apply button
                      SizedBox(
                        width: double.infinity,
                        height: 24.h,
                        child: ElevatedButton(
                          onPressed: () => controller.applyEffect(effect),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected 
                                ? ColorConstants.primaryColor 
                                : ColorConstants.primaryColor.withOpacity(0.7),
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                          child: Text(
                            isSelected ? 'Applied' : 'Apply',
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

  Widget _buildEffectThumbnail() {
    if (effect.thumbnailUrl.isNotEmpty) {
      return Image.network(
        effect.thumbnailUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildDefaultThumbnail(),
      );
    }
    
    return _buildDefaultThumbnail();
  }

  Widget _buildDefaultThumbnail() {
    return Container(
      color: _getCategoryColor(effect.category),
      child: Center(
        child: Icon(
          _getCategoryIcon(effect.category),
          size: 32.sp,
          color: Colors.white,
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'glitch':
        return Colors.red;
      case 'blur':
        return Colors.blue;
      case 'retro':
        return Colors.orange;
      case 'particles':
        return Colors.purple;
      case 'ripple':
        return Colors.cyan;
      case 'firework':
        return Colors.yellow;
      default:
        return ColorConstants.primaryColor;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'glitch':
        return Icons.electrical_services;
      case 'blur':
        return Icons.blur_on;
      case 'retro':
        return Icons.filter_vintage;
      case 'particles':
        return Icons.scatter_plot;
      case 'ripple':
        return Icons.waves;
      case 'firework':
        return Icons.celebration;
      default:
        return Icons.auto_fix_high;
    }
  }
}
