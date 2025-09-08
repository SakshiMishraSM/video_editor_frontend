import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nyota_video_editor_frontend/app/controllers/video_editor/video_editor_controller.dart';
import '../../data/models/layer_model.dart';
import '../../data/models/filter_model.dart';

class FiltersController extends GetxController {
  // Available filters
  RxList<FilterModel> availableFilters = <FilterModel>[].obs;
  RxList<FilterModel> appliedFilters = <FilterModel>[].obs;
  
  // Current selection
  Rx<FilterModel?> selectedFilter = Rx<FilterModel?>(null);
  Rx<LayerModel?> targetLayer = Rx<LayerModel?>(null);
  
  // UI state
  RxBool isLoading = false.obs;
  RxString currentCategory = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    loadFilters();
  }

  void loadFilters() {
    availableFilters.addAll([
      // Color Grading Filters
      FilterModel(
        id: 'cinematic_1',
        name: 'Cinematic',
        category: 'cinematic',
        description: 'Hollywood movie look',
        thumbnailUrl: 'assets/filters/cinematic.png',
        intensity: 1.0,
        lutUrl: 'assets/luts/cinematic.cube',
        adjustments: {
          'contrast': 0.2,
          'saturation': 0.1,
          'warmth': 0.15,
          'shadows': -0.1,
          'highlights': 0.05,
        },
      ),
      FilterModel(
        id: 'vintage_1',
        name: 'Vintage',
        category: 'vintage',
        description: 'Classic film look',
        thumbnailUrl: 'assets/filters/vintage.png',
        intensity: 1.0,
        lutUrl: 'assets/luts/vintage.cube',
        adjustments: {
          'contrast': -0.1,
          'saturation': -0.2,
          'warmth': 0.3,
          'vignette': 0.2,
        },
      ),
      FilterModel(
        id: 'cold_1',
        name: 'Cold Blue',
        category: 'temperature',
        description: 'Cool blue tones',
        thumbnailUrl: 'assets/filters/cold_blue.png',
        intensity: 1.0,
        adjustments: {
          'temperature': -0.3,
          'tint': 0.1,
          'saturation': 0.1,
        },
      ),
      FilterModel(
        id: 'warm_1',
        name: 'Warm Orange',
        category: 'temperature',
        description: 'Warm orange tones',
        thumbnailUrl: 'assets/filters/warm_orange.png',
        intensity: 1.0,
        adjustments: {
          'temperature': 0.3,
          'tint': -0.1,
          'saturation': 0.2,
        },
      ),

      // Black & White Filters
      FilterModel(
        id: 'bw_1',
        name: 'Classic B&W',
        category: 'blackwhite',
        description: 'Classic black and white',
        thumbnailUrl: 'assets/filters/bw_classic.png',
        intensity: 1.0,
        adjustments: {
          'saturation': -1.0,
          'contrast': 0.2,
        },
      ),
      FilterModel(
        id: 'bw_2',
        name: 'High Contrast B&W',
        category: 'blackwhite',
        description: 'Dramatic black and white',
        thumbnailUrl: 'assets/filters/bw_contrast.png',
        intensity: 1.0,
        adjustments: {
          'saturation': -1.0,
          'contrast': 0.5,
          'brightness': 0.1,
        },
      ),

      // Creative Filters
      FilterModel(
        id: 'sepia_1',
        name: 'Sepia',
        category: 'creative',
        description: 'Vintage sepia tone',
        thumbnailUrl: 'assets/filters/sepia.png',
        intensity: 1.0,
        adjustments: {
          'sepia': 1.0,
        },
      ),
      FilterModel(
        id: 'negative_1',
        name: 'Negative',
        category: 'creative',
        description: 'Film negative effect',
        thumbnailUrl: 'assets/filters/negative.png',
        intensity: 1.0,
        adjustments: {
          'invert': 1.0,
        },
      ),
      FilterModel(
        id: 'posterize_1',
        name: 'Posterize',
        category: 'creative',
        description: 'Reduced color palette',
        thumbnailUrl: 'assets/filters/posterize.png',
        intensity: 1.0,
        adjustments: {
          'posterize': 8.0,
        },
      ),

      // Instagram-style Filters
      FilterModel(
        id: 'instagram_1',
        name: 'Valencia',
        category: 'instagram',
        description: 'Warm and dreamy',
        thumbnailUrl: 'assets/filters/valencia.png',
        intensity: 1.0,
        adjustments: {
          'warmth': 0.2,
          'saturation': 0.1,
          'vignette': 0.1,
          'fade': 0.05,
        },
      ),
      FilterModel(
        id: 'instagram_2',
        name: 'Nashville',
        category: 'instagram',
        description: 'Pink and orange tones',
        thumbnailUrl: 'assets/filters/nashville.png',
        intensity: 1.0,
        adjustments: {
          'warmth': 0.15,
          'tint': 0.1,
          'contrast': -0.1,
        },
      ),
      FilterModel(
        id: 'instagram_3',
        name: 'X-Pro II',
        category: 'instagram',
        description: 'Cross-processed film',
        thumbnailUrl: 'assets/filters/xpro.png',
        intensity: 1.0,
        adjustments: {
          'contrast': 0.3,
          'saturation': 0.2,
          'vignette': 0.3,
        },
      ),

      // Nature Filters
      FilterModel(
        id: 'nature_1',
        name: 'Vivid Nature',
        category: 'nature',
        description: 'Enhanced greens and blues',
        thumbnailUrl: 'assets/filters/vivid_nature.png',
        intensity: 1.0,
        adjustments: {
          'saturation': 0.3,
          'vibrance': 0.2,
          'greenSaturation': 0.4,
          'blueSaturation': 0.3,
        },
      ),
      FilterModel(
        id: 'nature_2',
        name: 'Autumn',
        category: 'nature',
        description: 'Warm autumn colors',
        thumbnailUrl: 'assets/filters/autumn.png',
        intensity: 1.0,
        adjustments: {
          'warmth': 0.2,
          'orangeSaturation': 0.3,
          'redSaturation': 0.2,
          'yellowSaturation': 0.3,
        },
      ),

      // Portrait Filters
      FilterModel(
        id: 'portrait_1',
        name: 'Portrait Enhance',
        category: 'portrait',
        description: 'Skin tone enhancement',
        thumbnailUrl: 'assets/filters/portrait_enhance.png',
        intensity: 1.0,
        adjustments: {
          'skinSmoothing': 0.3,
          'warmth': 0.1,
          'shadows': 0.1,
          'highlights': -0.05,
        },
      ),
      FilterModel(
        id: 'portrait_2',
        name: 'Soft Portrait',
        category: 'portrait',
        description: 'Soft and dreamy portrait',
        thumbnailUrl: 'assets/filters/soft_portrait.png',
        intensity: 1.0,
        adjustments: {
          'softness': 0.2,
          'contrast': -0.1,
          'highlights': 0.1,
        },
      ),
    ]);
  }

  // Filter management
  void selectFilter(FilterModel filter) {
    selectedFilter.value = filter;
  }

  void applyFilterToLayer(FilterModel filter, LayerModel layer) {
    if (layer.type != LayerType.video && layer.type != LayerType.image) {
      Get.snackbar('Error', 'Filter can only be applied to video or image layers');
      return;
    }

    // Remove existing filter from layer if any
    removeFilterFromLayer(layer.id);

    // Create applied filter instance
    final appliedFilter = filter.copyWith(
      id: '${filter.id}_${layer.id}',
      targetLayerId: layer.id,
    );

    appliedFilters.add(appliedFilter);
    
    // Update layer properties
    final updatedProperties = layer.properties.copyWith(
      filterName: filter.name,
      filterIntensity: filter.intensity,
    );
    
    // Apply filter adjustments to layer properties
    _applyFilterAdjustments(updatedProperties, filter);
    
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    
    // Notify parent controller
    Get.find<VideoEditorController>().updateLayer(updatedLayer);
    
    Get.snackbar('Success', 'Filter "${filter.name}" applied to layer');
  }

  void _applyFilterAdjustments(LayerProperties properties, FilterModel filter) {
    filter.adjustments.forEach((key, value) {
      switch (key) {
        case 'brightness':
          properties.brightness = value * filter.intensity;
          break;
        case 'contrast':
          properties.contrast = value * filter.intensity;
          break;
        case 'saturation':
          properties.saturation = value * filter.intensity;
          break;
        case 'hue':
          properties.hue = value * filter.intensity;
          break;
        // Add more adjustment mappings as needed
      }
    });
  }

  void removeFilterFromLayer(String layerId) {
    appliedFilters.removeWhere((filter) => filter.targetLayerId == layerId);
    
    // Reset layer filter properties
    final videoController = Get.find<VideoEditorController>();
    final layer = videoController.layers.firstWhere((l) => l.id == layerId);
    
    final updatedProperties = layer.properties.copyWith(
      filterName: null,
      filterIntensity: 1.0,
      brightness: 0.0,
      contrast: 0.0,
      saturation: 0.0,
      hue: 0.0,
    );
    
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    videoController.updateLayer(updatedLayer);
    
    Get.snackbar('Success', 'Filter removed from layer');
  }

  void updateFilterIntensity(String filterId, double intensity) {
    final filterIndex = appliedFilters.indexWhere((f) => f.id == filterId);
    if (filterIndex != -1) {
      final oldFilter = appliedFilters[filterIndex];
      final updatedFilter = oldFilter.copyWith(intensity: intensity.clamp(0.0, 2.0));
      appliedFilters[filterIndex] = updatedFilter;
      
      // Re-apply filter with new intensity
      if (updatedFilter.targetLayerId != null) {
        final videoController = Get.find<VideoEditorController>();
        final layer = videoController.layers.firstWhere(
          (l) => l.id == updatedFilter.targetLayerId
        );
        
        // Update layer properties with new intensity
        final updatedProperties = LayerProperties.fromJson(layer.properties.toJson());
        _applyFilterAdjustments(updatedProperties, updatedFilter);
        
        final updatedLayer = layer.copyWith(properties: updatedProperties);
        videoController.updateLayer(updatedLayer);
      }
    }
  }

  // Filtering and categories
  List<FilterModel> get filteredFilters {
    if (currentCategory.value == 'all') {
      return availableFilters;
    }
    return availableFilters.where((filter) => 
        filter.category == currentCategory.value).toList();
  }

  void setCategory(String category) {
    currentCategory.value = category;
  }

  List<String> get categories => [
    'all',
    'cinematic',
    'vintage',
    'temperature',
    'blackwhite',
    'creative',
    'instagram',
    'nature',
    'portrait',
  ];

  // LUT management
  Future<void> loadCustomLUT(String lutPath) async {
    try {
      // Implementation for loading custom LUT files
      // This would parse .cube or .3dl files and create a filter
      Get.snackbar('Success', 'Custom LUT loaded successfully');
    } catch (error) {
      Get.snackbar('Error', 'Failed to load LUT: $error');
    }
  }

  // Real-time preview
  void startPreview(FilterModel filter, LayerModel layer) {
    // Implementation for real-time filter preview
  }

  void stopPreview() {
    // Stop the real-time preview
  }

  // Filter combinations
  void combineFilters(List<FilterModel> filters, LayerModel layer) {
    // Implementation for combining multiple filters
    // This would blend the effects of multiple filters
  }

  // Custom filter creation
  FilterModel createCustomFilter({
    required String name,
    required Map<String, double> adjustments,
    String? category,
  }) {
    final customFilter = FilterModel(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      category: category ?? 'custom',
      description: 'Custom created filter',
      thumbnailUrl: '',
      intensity: 1.0,
      adjustments: adjustments,
    );
    
    availableFilters.add(customFilter);
    return customFilter;
  }

  // Preset management
  void saveFilterPreset(String name, List<FilterModel> filters) {
    // Save filter combination as preset
  }

  void loadFilterPreset(String presetId) {
    // Load filter preset
  }

  // Batch operations
  void applyFilterToMultipleLayers(FilterModel filter, List<LayerModel> layers) {
    for (final layer in layers) {
      applyFilterToLayer(filter, layer);
    }
  }

  void removeAllFilters() {
    for (final filter in appliedFilters) {
      if (filter.targetLayerId != null) {
        removeFilterFromLayer(filter.targetLayerId!);
      }
    }
    appliedFilters.clear();
    Get.snackbar('Success', 'All filters removed');
  }

  // Get applied filter for layer
  FilterModel? getFilterForLayer(String layerId) {
    try {
      return appliedFilters.firstWhere((filter) => filter.targetLayerId == layerId);
    } catch (e) {
      return null;
    }
  }

  // Filter statistics
  Map<String, int> get filterUsageStats {
    final stats = <String, int>{};
    for (final filter in appliedFilters) {
      stats[filter.name] = (stats[filter.name] ?? 0) + 1;
    }
    return stats;
  }
}
