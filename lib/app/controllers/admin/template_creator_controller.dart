import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/template_model.dart';
import '../../data/models/slide_model.dart';
import '../../data/models/layer_model.dart';
import '../../data/repositories/admin_repository.dart';
import '../../utils/constants/app_constants.dart';
import '../common/media_controller.dart';

class TemplateCreatorController extends GetxController {
  final AdminRepository _adminRepository = Get.find<AdminRepository>();
  final MediaController _mediaController = Get.find<MediaController>();

  // Template properties
  Rx<TemplateModel?> currentTemplate = Rx<TemplateModel?>(null);
  RxList<SlideModel> slides = <SlideModel>[].obs;
  RxInt currentSlideIndex = 0.obs;
  Rx<SlideModel?> currentSlide = Rx<SlideModel?>(null);

  // UI state
  RxBool isCreating = false.obs;
  RxBool isSaving = false.obs;
  RxBool isPreviewMode = false.obs;
  RxString previewError = ''.obs;

  // Layer selection and editing
  Rx<LayerModel?> selectedLayer = Rx<LayerModel?>(null);
  RxBool isEditingLayer = false.obs;

  // Form controllers
  final TextEditingController templateNameController = TextEditingController();
  final TextEditingController templateDescriptionController = TextEditingController();
  final TextEditingController slideNameController = TextEditingController();
  final TextEditingController slideDurationController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    initializeNewTemplate();
    
    // Listen to current slide changes
    currentSlideIndex.listen((index) {
      if (index >= 0 && index < slides.length) {
        currentSlide.value = slides[index];
        selectedLayer.value = null; // Clear layer selection
      }
    });
  }

  @override
  void onClose() {
    templateNameController.dispose();
    templateDescriptionController.dispose();
    slideNameController.dispose();
    slideDurationController.dispose();
    super.onClose();
  }

  // Initialize new template
  void initializeNewTemplate() {
    final template = TemplateModel(
      name: 'New Template',
      category: 'promotional',
      thumbnail: '',
      createdBy: 'admin', // Should be current admin user ID
    );

    // Create first slide
    final firstSlide = SlideModel(
      name: 'Slide 1',
      duration: 5.0,
    );

    slides.clear();
    slides.add(firstSlide);
    currentTemplate.value = template.copyWith(slides: slides);
    currentSlideIndex.value = 0;
    currentSlide.value = firstSlide;

    templateNameController.text = template.name;
    templateDescriptionController.text = template.description;
  }

  // Template Management
  Future<void> saveTemplate() async {
    if (!_validateTemplate()) return;

    try {
      isSaving.value = true;

      final template = _buildTemplateFromUI();
      
      if (currentTemplate.value!.id.isEmpty) {
        // Create new template
        final savedTemplate = await _adminRepository.createTemplate(template);
        currentTemplate.value = savedTemplate;
        Get.snackbar('Success', 'Template created successfully!',
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        // Update existing template
        final updatedTemplate = await _adminRepository.updateTemplate(
          currentTemplate.value!.id, 
          template
        );
        currentTemplate.value = updatedTemplate;
        Get.snackbar('Success', 'Template updated successfully!',
            backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to save template: $error',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isSaving.value = false;
    }
  }

  bool _validateTemplate() {
    if (templateNameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Template name is required');
      return false;
    }

    if (slides.isEmpty) {
      Get.snackbar('Error', 'Template must have at least one slide');
      return false;
    }

    return true;
  }

  TemplateModel _buildTemplateFromUI() {
    return currentTemplate.value!.copyWith(
      name: templateNameController.text.trim(),
      description: templateDescriptionController.text.trim(),
      slides: List.from(slides),
      updatedAt: DateTime.now(),
    );
  }

  // Slide Management
  void addSlide() {
    final newSlide = SlideModel(
      name: 'Slide ${slides.length + 1}',
      duration: 5.0,
    );

    slides.add(newSlide);
    currentSlideIndex.value = slides.length - 1;
    
    Get.snackbar('Success', 'New slide added');
  }

  void duplicateSlide(int index) {
    if (index >= 0 && index < slides.length) {
      final originalSlide = slides[index];
      final duplicatedSlide = SlideModel(
        name: '${originalSlide.name} (Copy)',
        duration: originalSlide.duration,
        background: SlideBackground(
          type: originalSlide.background.type,
          value: originalSlide.background.value,
          opacity: originalSlide.background.opacity,
        ),
        layers: originalSlide.layers.map((layer) => LayerModel(
          type: layer.type,
          name: '${layer.name} (Copy)',
          mediaUrl: layer.mediaUrl,
          startTime: layer.startTime,
          endTime: layer.endTime,
          zIndex: layer.zIndex,
          visible: layer.visible,
          locked: layer.locked,
          opacity: layer.opacity,
          transform: LayerTransform(
            x: layer.transform.x,
            y: layer.transform.y,
            width: layer.transform.width,
            height: layer.transform.height,
            rotation: layer.transform.rotation,
            scaleX: layer.transform.scaleX,
            scaleY: layer.transform.scaleY,
          ),
          properties: LayerProperties.fromJson(layer.properties.toJson()),
          isPlaceholder: layer.isPlaceholder,
          placeholderType: layer.placeholderType,
          placeholderText: layer.placeholderText,
        )).toList(),
      );

      slides.insert(index + 1, duplicatedSlide);
      currentSlideIndex.value = index + 1;
      
      Get.snackbar('Success', 'Slide duplicated');
    }
  }

  void removeSlide(int index) {
    if (slides.length > 1 && index >= 0 && index < slides.length) {
      slides.removeAt(index);
      
      // Adjust current index
      if (currentSlideIndex.value >= slides.length) {
        currentSlideIndex.value = slides.length - 1;
      } else if (currentSlideIndex.value > index) {
        currentSlideIndex.value--;
      }
      
      Get.snackbar('Success', 'Slide removed');
    } else {
      Get.snackbar('Error', 'Template must have at least one slide');
    }
  }

  void reorderSlides(int oldIndex, int newIndex) {
    if (oldIndex != newIndex) {
      final slide = slides.removeAt(oldIndex);
      slides.insert(newIndex, slide);
      
      // Update current index
      if (currentSlideIndex.value == oldIndex) {
        currentSlideIndex.value = newIndex;
      } else if (currentSlideIndex.value > oldIndex && currentSlideIndex.value <= newIndex) {
        currentSlideIndex.value--;
      } else if (currentSlideIndex.value < oldIndex && currentSlideIndex.value >= newIndex) {
        currentSlideIndex.value++;
      }
    }
  }

  void updateSlideDuration(int slideIndex, double duration) {
    if (slideIndex >= 0 && slideIndex < slides.length) {
      slides[slideIndex] = slides[slideIndex].copyWith(duration: duration);
      
      // Update all layer end times for this slide
      for (var layer in slides[slideIndex].layers) {
        if (layer.endTime > duration) {
          layer.endTime = duration;
        }
      }
    }
  }

  void updateSlideBackground(int slideIndex, SlideBackground background) {
    if (slideIndex >= 0 && slideIndex < slides.length) {
      slides[slideIndex] = slides[slideIndex].copyWith(background: background);
    }
  }

  // Layer Management
  void addLayerToCurrentSlide(LayerType type, {
    String? name,
    String? mediaUrl,
    bool isPlaceholder = false,
    PlaceholderType? placeholderType,
    String? placeholderText,
  }) {
    if (currentSlide.value == null) return;

    final layer = LayerModel(
      type: type,
      name: name ?? '${type.name.capitalize} Layer',
      mediaUrl: mediaUrl,
      endTime: currentSlide.value!.duration,
      zIndex: currentSlide.value!.layers.length,
      isPlaceholder: isPlaceholder,
      placeholderType: placeholderType,
      placeholderText: placeholderText,
    );

    // Set default properties based on layer type
    _setDefaultLayerProperties(layer, type);

    final slideIndex = currentSlideIndex.value;
    slides[slideIndex] = slides[slideIndex].copyWith(
      layers: [...slides[slideIndex].layers, layer]
    );

    selectedLayer.value = layer;
    Get.snackbar('Success', 'Layer added to slide');
  }

  void _setDefaultLayerProperties(LayerModel layer, LayerType type) {
    switch (type) {
      case LayerType.text:
        layer.properties.text = layer.isPlaceholder ? 
            (layer.placeholderText ?? 'Enter your text here') : 
            'Sample Text';
        layer.properties.fontSize = 32;
        layer.properties.color = '#FFFFFF';
        layer.properties.textAlign = 'center';
        layer.transform.width = 400;
        layer.transform.height = 100;
        layer.transform.x = 100;
        layer.transform.y = 100;
        break;
      case LayerType.image:
        if (layer.isPlaceholder) {
          layer.placeholderText ??= 'Upload your image here';
        }
        layer.transform.width = 300;
        layer.transform.height = 200;
        layer.transform.x = 50;
        layer.transform.y = 50;
        break;
      case LayerType.video:
        if (layer.isPlaceholder) {
          layer.placeholderText ??= 'Upload your video here';
        }
        layer.transform.width = 400;
        layer.transform.height = 300;
        layer.transform.x = 50;
        layer.transform.y = 50;
        break;
      case LayerType.sticker:
        layer.transform.width = 100;
        layer.transform.height = 100;
        layer.transform.x = 200;
        layer.transform.y = 200;
        break;
      default:
        break;
    }
  }

  void removeLayerFromCurrentSlide(String layerId) {
    if (currentSlide.value == null) return;

    final slideIndex = currentSlideIndex.value;
    final updatedLayers = slides[slideIndex].layers
        .where((layer) => layer.id != layerId)
        .toList();
    
    slides[slideIndex] = slides[slideIndex].copyWith(layers: updatedLayers);

    if (selectedLayer.value?.id == layerId) {
      selectedLayer.value = null;
    }

    Get.snackbar('Success', 'Layer removed from slide');
  }

  void selectLayer(LayerModel layer) {
    selectedLayer.value = layer;
    isEditingLayer.value = true;
  }

  void deselectLayer() {
    selectedLayer.value = null;
    isEditingLayer.value = false;
  }

  void updateSelectedLayer(LayerModel updatedLayer) {
    if (selectedLayer.value == null || currentSlide.value == null) return;

    final slideIndex = currentSlideIndex.value;
    final layerIndex = slides[slideIndex].layers
        .indexWhere((layer) => layer.id == selectedLayer.value!.id);

    if (layerIndex != -1) {
      slides[slideIndex].layers[layerIndex] = updatedLayer;
      selectedLayer.value = updatedLayer;
      slides.refresh();
    }
  }

  void reorderLayersInCurrentSlide(int oldIndex, int newIndex) {
    if (currentSlide.value == null) return;

    final slideIndex = currentSlideIndex.value;
    final layers = List<LayerModel>.from(slides[slideIndex].layers);
    
    final layer = layers.removeAt(oldIndex);
    layers.insert(newIndex, layer);
    
    // Update z-index
    for (int i = 0; i < layers.length; i++) {
      layers[i].zIndex = i;
    }

    slides[slideIndex] = slides[slideIndex].copyWith(layers: layers);
  }

  // Placeholder Management
  void createImagePlaceholder() {
    addLayerToCurrentSlide(
      LayerType.placeholder,
      name: 'Image Placeholder',
      isPlaceholder: true,
      placeholderType: PlaceholderType.image,
      placeholderText: 'Upload your image here',
    );
  }

  void createVideoPlaceholder() {
    addLayerToCurrentSlide(
      LayerType.placeholder,
      name: 'Video Placeholder',
      isPlaceholder: true,
      placeholderType: PlaceholderType.video,
      placeholderText: 'Upload your video here',
    );
  }

  void createTextPlaceholder() {
    addLayerToCurrentSlide(
      LayerType.placeholder,
      name: 'Text Placeholder',
      isPlaceholder: true,
      placeholderType: PlaceholderType.text,
      placeholderText: 'Enter your text here',
    );
  }

  void createLogoPlaceholder() {
    addLayerToCurrentSlide(
      LayerType.placeholder,
      name: 'Logo Placeholder',
      isPlaceholder: true,
      placeholderType: PlaceholderType.logo,
      placeholderText: 'Upload your logo here',
    );
  }

  // Preview and Export
  void togglePreviewMode() {
    isPreviewMode.value = !isPreviewMode.value;
    if (isPreviewMode.value) {
      _startPreview();
    } else {
      _stopPreview();
    }
  }

  void _startPreview() {
    // Implement preview logic
    // This would play through all slides with their durations
  }

  void _stopPreview() {
    // Stop preview logic
  }

  // JSON Generation and Export
  Map<String, dynamic> generateTemplateJSON() {
    final template = _buildTemplateFromUI();
    final json = template.toJson();
    
    // Add additional metadata for template JSON
    json['generatedAt'] = DateTime.now().toIso8601String();
    json['version'] = AppConstants.appVersion;
    json['totalDuration'] = template.totalDuration;
    json['slideCount'] = template.slides.length;
    json['layerCount'] = template.totalLayers;
    
    return json;
  }

  Future<void> exportTemplateJSON() async {
    try {
      final json = generateTemplateJSON();
      
      // Save JSON to file or share
      // Implementation depends on platform
      Get.snackbar('Success', 'Template JSON generated successfully!');
      
      // For debugging, print the JSON
      print('Template JSON: ${json.toString()}');
      
    } catch (error) {
      Get.snackbar('Error', 'Failed to generate JSON: $error');
    }
  }

  // Asset Management
  Future<void> uploadAssetForLayer(LayerModel layer) async {
    try {
      String? assetUrl;
      
      if (layer.type == LayerType.image) {
        assetUrl = await _mediaController.pickAndUploadImage();
      } else if (layer.type == LayerType.video) {
        assetUrl = await _mediaController.pickAndUploadVideo();
      } else if (layer.type == LayerType.audio) {
        assetUrl = await _mediaController.pickAndUploadAudio();
      }

      if (assetUrl != null) {
        final updatedLayer = layer.copyWith(mediaUrl: assetUrl);
        updateSelectedLayer(updatedLayer);
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to upload asset: $error');
    }
  }

  // Template Categories
  List<String> get templateCategories => [
    'social-media',
    'marketing',
    'education',
    'business',
    'entertainment',
    'wedding',
    'birthday',
    'holiday',
    'promotional',
    'intro',
    'outro',
    'logo-reveal',
  ];

  // Animation Types
  List<String> get animationTypes => [
    'fadeIn',
    'fadeOut',
    'slideIn',
    'slideOut',
    'zoom',
    'rotate',
    'bounce',
    'pulse',
    'shake',
    'flip',
  ];

  // Effect Types
  List<String> get effectTypes => [
    'glitch',
    'blur',
    'retro',
    'firework',
    'ripple',
    'particles',
    'snow',
    'rain',
  ];
}

extension StringExtension on String {
  String get capitalize {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
