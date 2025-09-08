import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../controllers/video_editor/effects_controller.dart';
import '../../../utils/constants/color_constants.dart';
import '../widgets/effects_grid.dart';
import '../widgets/slider_controls.dart';

class EffectsPanelView extends GetView<EffectsController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.darkBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildCategoryTabs(),
          Expanded(child: _buildEffectsContent()),
          _buildEffectControls(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('Effects'),
      backgroundColor: ColorConstants.darkSurfaceColor,
      actions: [
        IconButton(
          onPressed: controller.clearAllEffects,
          icon: Icon(Icons.clear_all),
          tooltip: 'Clear All Effects',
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

  Widget _buildEffectsContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(child: CircularProgressIndicator());
      }
      
      if (controller.filteredEffects.isEmpty) {
        return _buildEmptyState();
      }
      
      return EffectsGrid(effects: controller.filteredEffects);
    });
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
            'No effects in this category',
            style: TextStyle(
              color: ColorConstants.darkTextSecondaryColor,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEffectControls() {
    return Obx(() {
      final selectedEffect = controller.selectedEffect.value;
      if (selectedEffect == null) {
        return SizedBox.shrink();
      }
      
      return Container(
        height: 200.h,
        color: ColorConstants.darkSurfaceColor,
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    selectedEffect.name,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: ColorConstants.darkTextPrimaryColor,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => controller.removeEffect(selectedEffect.id),
                  icon: Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            
            SizedBox(height: 16.h),
            
            // Effect Intensity
            SliderControls(
              label: 'Intensity',
              value: selectedEffect.intensity,
              min: 0.0,
              max: 2.0,
              onChanged: (value) => controller.updateEffectIntensity(selectedEffect.id, value),
              displayValue: '${(selectedEffect.intensity * 100).toInt()}%',
            ),
            
            SizedBox(height: 16.h),
            
            // Effect-specific controls
            _buildEffectSpecificControls(selectedEffect),
          ],
        ),
      );
    });
  }

  Widget _buildEffectSpecificControls(effect) {
    switch (effect.category) {
      case 'glitch':
        return _buildGlitchControls(effect);
      case 'blur':
        return _buildBlurControls(effect);
      case 'particles':
        return _buildParticleControls(effect);
      default:
        return SizedBox.shrink();
    }
  }

  Widget _buildGlitchControls(effect) {
    return Column(
      children: [
        SliderControls(
          label: 'Frequency',
          value: effect.parameters['frequency'] ?? 5.0,
          min: 1.0,
          max: 20.0,
          onChanged: (value) => controller.updateEffectParameter(effect.id, 'frequency', value),
          displayValue: '${(effect.parameters['frequency'] ?? 5.0).toStringAsFixed(1)}',
        ),
      ],
    );
  }

  Widget _buildBlurControls(effect) {
    return Column(
      children: [
        SliderControls(
          label: 'Blur Radius',
          value: effect.parameters['radius'] ?? 5.0,
          min: 0.0,
          max: 20.0,
          onChanged: (value) => controller.updateEffectParameter(effect.id, 'radius', value),
          displayValue: '${(effect.parameters['radius'] ?? 5.0).toStringAsFixed(1)}px',
        ),
      ],
    );
  }

  Widget _buildParticleControls(effect) {
    return Column(
      children: [
        SliderControls(
          label: 'Particle Count',
          value: effect.parameters['count'] ?? 100.0,
          min: 10.0,
          max: 500.0,
          divisions: 49,
          onChanged: (value) => controller.updateEffectParameter(effect.id, 'count', value),
          displayValue: '${(effect.parameters['count'] ?? 100.0).toInt()}',
        ),
      ],
    );
  }
}
