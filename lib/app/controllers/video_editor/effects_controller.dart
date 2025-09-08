import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nyota_video_editor_frontend/app/controllers/video_editor/video_editor_controller.dart';
import '../../data/models/layer_model.dart';
import '../../data/models/effect_model.dart';

class EffectsController extends GetxController {
  // Available effects
  RxList<EffectModel> availableEffects = <EffectModel>[].obs;
  RxList<EffectModel> appliedEffects = <EffectModel>[].obs;
  
  // Current selection
  Rx<EffectModel?> selectedEffect = Rx<EffectModel?>(null);
  Rx<LayerModel?> targetLayer = Rx<LayerModel?>(null);
  
  // UI state
  RxBool isLoading = false.obs;
  RxString currentCategory = 'all'.obs;
  RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadEffects();
  }

  void loadEffects() {
    availableEffects.addAll([
      // Glitch Effects
      EffectModel(
        id: 'glitch_1',
        name: 'Digital Glitch',
        category: 'glitch',
        description: 'Digital distortion effect',
        thumbnailUrl: 'assets/effects/glitch_digital.png',
        intensity: 1.0,
        parameters: {
          'frequency': 5.0,
          'amplitude': 0.1,
          'colorSeparation': true,
        },
      ),
      EffectModel(
        id: 'glitch_2',
        name: 'RGB Shift',
        category: 'glitch',
        description: 'Color channel separation',
        thumbnailUrl: 'assets/effects/glitch_rgb.png',
        intensity: 1.0,
        parameters: {
          'redShift': 5.0,
          'greenShift': 0.0,
          'blueShift': -5.0,
        },
      ),
      EffectModel(
        id: 'glitch_3',
        name: 'Static Noise',
        category: 'glitch',
        description: 'TV static overlay',
        thumbnailUrl: 'assets/effects/glitch_static.png',
        intensity: 0.3,
        parameters: {
          'noiseAmount': 0.5,
          'grainSize': 1.0,
        },
      ),

      // Blur Effects
      EffectModel(
        id: 'blur_1',
        name: 'Gaussian Blur',
        category: 'blur',
        description: 'Smooth blur effect',
        thumbnailUrl: 'assets/effects/blur_gaussian.png',
        intensity: 5.0,
        parameters: {
          'radius': 5.0,
        },
      ),
      EffectModel(
        id: 'blur_2',
        name: 'Motion Blur',
        category: 'blur',
        description: 'Directional motion blur',
        thumbnailUrl: 'assets/effects/blur_motion.png',
        intensity: 10.0,
        parameters: {
          'angle': 0.0,
          'distance': 10.0,
        },
      ),
      EffectModel(
        id: 'blur_3',
        name: 'Radial Blur',
        category: 'blur',
        description: 'Circular blur from center',
        thumbnailUrl: 'assets/effects/blur_radial.png',
        intensity: 1.0,
        parameters: {
          'centerX': 0.5,
          'centerY': 0.5,
          'strength': 1.0,
        },
      ),

      // Retro Effects
      EffectModel(
        id: 'retro_1',
        name: 'VHS',
        category: 'retro',
        description: 'Vintage VHS tape effect',
        thumbnailUrl: 'assets/effects/retro_vhs.png',
        intensity: 1.0,
        parameters: {
          'scanlines': true,
          'colorBleeding': 0.3,
          'noise': 0.2,
        },
      ),
      EffectModel(
        id: 'retro_2',
        name: 'Film Grain',
        category: 'retro',
        description: 'Old film texture',
        thumbnailUrl: 'assets/effects/retro_film.png',
        intensity: 0.5,
        parameters: {
          'grainAmount': 0.5,
          'grainSize': 1.5,
        },
      ),
      EffectModel(
        id: 'retro_3',
        name: '8-Bit',
        category: 'retro',
        description: 'Pixelated retro game style',
        thumbnailUrl: 'assets/effects/retro_8bit.png',
        intensity: 8.0,
        parameters: {
          'pixelSize': 8.0,
          'colorReduction': 16,
        },
      ),

      // Particle Effects
      EffectModel(
        id: 'particle_1',
        name: 'Fireworks',
        category: 'particles',
        description: 'Explosive firework particles',
        thumbnailUrl: 'assets/effects/particle_fireworks.png',
        intensity: 1.0,
        parameters: {
          'particleCount': 100,
          'explosionRadius': 50.0,
          'colors': ['#FF0000', '#00FF00', '#0000FF', '#FFFF00'],
        },
      ),
      EffectModel(
        id: 'particle_2',
        name: 'Snow',
        category: 'particles',
        description: 'Falling snow particles',
        thumbnailUrl: 'assets/effects/particle_snow.png',
        intensity: 1.0,
        parameters: {
          'particleCount': 200,
          'fallSpeed': 2.0,
          'windEffect': 0.5,
        },
      ),
      EffectModel(
        id: 'particle_3',
        name: 'Rain',
        category: 'particles',
        description: 'Realistic rain drops',
        thumbnailUrl: 'assets/effects/particle_rain.png',
        intensity: 1.0,
        parameters: {
          'particleCount': 300,
          'fallSpeed': 5.0,
          'angle': 15.0,
        },
      ),

      // Ripple Effects
      EffectModel(
        id: 'ripple_1',
        name: 'Water Ripple',
        category: 'ripple',
        description: 'Water surface ripples',
        thumbnailUrl: 'assets/effects/ripple_water.png',
        intensity: 1.0,
        parameters: {
          'amplitude': 10.0,
          'frequency': 5.0,
          'speed': 2.0,
        },
      ),
      EffectModel(
        id: 'ripple_2',
        name: 'Shockwave',
        category: 'ripple',
        description: 'Explosive shockwave',
        thumbnailUrl: 'assets/effects/ripple_shockwave.png',
        intensity: 1.0,
        parameters: {
          'centerX': 0.5,
          'centerY': 0.5,
          'radius': 100.0,
          'strength': 0.5,
        },
      ),
    ]);
  }

  // Effect management
  void selectEffect(EffectModel effect) {
    selectedEffect.value = effect;
  }

  void applyEffectToLayer(EffectModel effect, LayerModel layer) {
    if (layer.type != LayerType.video && layer.type != LayerType.image) {
      Get.snackbar('Error', 'Effect can only be applied to video or image layers');
      return;
    }

    // Create a copy of the effect with unique ID for this layer
    final appliedEffect = effect.copyWith(
      id: '${effect.id}_${layer.id}',
      targetLayerId: layer.id,
    );

    appliedEffects.add(appliedEffect);
    
    // Update layer properties
    final updatedProperties = layer.properties.copyWith(
      effectType: effect.name,
      effectIntensity: effect.intensity,
    );
    
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    
    // Notify parent controller
    Get.find<VideoEditorController>().updateLayer(updatedLayer);
    
    Get.snackbar('Success', 'Effect "${effect.name}" applied to layer');
  }

  void removeEffectFromLayer(String effectId, String layerId) {
    appliedEffects.removeWhere((effect) => 
        effect.id == effectId && effect.targetLayerId == layerId);
    
    Get.snackbar('Success', 'Effect removed from layer');
  }

  void updateEffectIntensity(String effectId, double intensity) {
    final effectIndex = appliedEffects.indexWhere((e) => e.id == effectId);
    if (effectIndex != -1) {
      appliedEffects[effectIndex] = appliedEffects[effectIndex].copyWith(
        intensity: intensity.clamp(0.0, 2.0),
      );
    }
  }

  void updateEffectParameter(String effectId, String parameterName, dynamic value) {
    final effectIndex = appliedEffects.indexWhere((e) => e.id == effectId);
    if (effectIndex != -1) {
      final currentParameters = Map<String, dynamic>.from(
        appliedEffects[effectIndex].parameters
      );
      currentParameters[parameterName] = value;
      
      appliedEffects[effectIndex] = appliedEffects[effectIndex].copyWith(
        parameters: currentParameters,
      );
    }
  }
  
  // Filtering and search
  List<EffectModel> get filteredEffects {
    var effects = availableEffects.where((effect) {
      final matchesCategory = currentCategory.value == 'all' || 
          effect.category == currentCategory.value;
      final matchesSearch = searchQuery.value.isEmpty ||
          effect.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          effect.description.toLowerCase().contains(searchQuery.value.toLowerCase());
      
      return matchesCategory && matchesSearch;
    }).toList();
    
    return effects;
  }

  void setCategory(String category) {
    currentCategory.value = category;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  List<String> get categories => [
    'all',
    'glitch',
    'blur',
    'retro',
    'particles',
    'ripple',
  ];

  // Presets management
  void saveEffectPreset(String name, List<EffectModel> effects) {
    // Implementation for saving custom effect presets
    // This could be saved to local storage or server
  }

  void loadEffectPreset(String presetId) {
    // Implementation for loading effect presets
  }

  // Real-time preview
  void startPreview(EffectModel effect, LayerModel layer) {
    // Implementation for real-time effect preview
    // This would apply the effect temporarily for preview
  }

  void stopPreview() {
    // Stop the real-time preview
  }

  // Animation and keyframes
  void animateEffect(String effectId, String property, 
      List<AnimationKeyframe> keyframes) {
    // Implementation for animating effect properties over time
  }

  // Batch operations
  void applyEffectToMultipleLayers(EffectModel effect, List<LayerModel> layers) {
    for (final layer in layers) {
      applyEffectToLayer(effect, layer);
    }
  }

  void removeAllEffectsFromLayer(String layerId) {
    appliedEffects.removeWhere((effect) => effect.targetLayerId == layerId);
  }

  void clearAllEffects() {
    appliedEffects.clear();
    Get.snackbar('Success', 'All effects cleared');
  }
}

class AnimationKeyframe {
  final double time;
  final dynamic value;
  final String easing;

  AnimationKeyframe({
    required this.time,
    required this.value,
    this.easing = 'linear',
  });
}
