import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nyota_video_editor_frontend/app/controllers/common/media_controller.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';
import '../../data/models/video_project_model.dart';
import '../../data/models/layer_model.dart';
import '../../data/repositories/video_repository.dart';
import '../../services/video_processing_service.dart';
import 'timeline_controller.dart';
import 'layer_controller.dart';
import 'draft_controller.dart';

class VideoEditorController extends GetxController {
  final VideoRepository _videoRepository = Get.find<VideoRepository>();
  final VideoProcessingService _videoProcessingService = Get.find<VideoProcessingService>();
  final TimelineController timelineController = Get.find<TimelineController>();
  final LayerController layerController = Get.find<LayerController>();
  final DraftController draftController = Get.find<DraftController>();

  // Core properties
  Rx<VideoProjectModel?> currentProject = Rx<VideoProjectModel?>(null);
  RxList<LayerModel> layers = <LayerModel>[].obs;
  Rx<LayerModel?> selectedLayer = Rx<LayerModel?>(null);
  
  // Video player
  VideoPlayerController? _videoPlayerController;
  RxBool isPlaying = false.obs;
  RxBool isLoading = false.obs;
  RxDouble currentPosition = 0.0.obs;
  RxDouble totalDuration = 0.0.obs;

  // UI state
  RxBool isFullscreen = false.obs;
  RxBool showTimeline = true.obs;
  RxBool showLayersPanel = true.obs;
  RxBool showPropertiesPanel = true.obs;
  RxString currentTool = 'select'.obs;

  // Auto-save
  Timer? _autoSaveTimer;
  RxBool hasUnsavedChanges = false.obs;

  @override
  void onInit() {
    super.onInit();
    _setupAutoSave();
    _listenToProjectChanges();
  }

  @override
  void onClose() {
    _autoSaveTimer?.cancel();
    _videoPlayerController?.dispose();
    super.onClose();
  }

  void _setupAutoSave() {
    _autoSaveTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (hasUnsavedChanges.value && currentProject.value != null) {
        _autoSave();
      }
    });
  }

  void _listenToProjectChanges() {
    layers.listen((_) {
      hasUnsavedChanges.value = true;
      _updateProjectLayers();
    });

    timelineController.totalDuration.listen((duration) {
      totalDuration.value = duration;
      hasUnsavedChanges.value = true;
    });
  }

  Future<void> _autoSave() async {
    if (currentProject.value != null) {
      await draftController.createAutoSave(currentProject.value!);
    }
  }

  void _updateProjectLayers() {
    if (currentProject.value != null) {
      currentProject.value = currentProject.value!.copyWith(layers: List.from(layers));
    }
  }

  // Project Management
  Future<void> loadProject(String projectId) async {
    try {
      isLoading.value = true;
      final project = await _videoRepository.getProject(projectId);
      
      if (project != null) {
        currentProject.value = project;
        layers.assignAll(project.layers);
        timelineController.loadProject(project);
        layerController.loadLayers(project.layers);
        
        // Initialize video player if there's a video layer
        _initializeVideoPlayer();
        
        hasUnsavedChanges.value = false;
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to load project: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createNewProject({
    required String name,
    String? templateId,
    VideoProjectSettings? settings,
  }) async {
    try {
      isLoading.value = true;
      
      final project = VideoProjectModel(
        name: name,
        templateId: templateId,
        settings: settings ?? VideoProjectSettings(),
      );

      final savedProject = await _videoRepository.createProject(project);
      currentProject.value = savedProject;
      layers.clear();
      
      timelineController.reset();
      layerController.reset();
      
      hasUnsavedChanges.value = false;
    } catch (error) {
      Get.snackbar('Error', 'Failed to create project: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveProject() async {
    if (currentProject.value == null) return;

    try {
      isLoading.value = true;
      
      final updatedProject = currentProject.value!.copyWith(
        layers: List.from(layers),
        timeline: timelineController.getTimelineData(),
        updatedAt: DateTime.now(),
      );

      await _videoRepository.updateProject(updatedProject);
      currentProject.value = updatedProject;
      hasUnsavedChanges.value = false;
      
      Get.snackbar('Success', 'Project saved successfully');
    } catch (error) {
      Get.snackbar('Error', 'Failed to save project: $error');
    } finally {
      isLoading.value = false;
    }
  }

  void _initializeVideoPlayer() {
    final videoLayers = layers.where((layer) => 
      layer.type == LayerType.video && layer.mediaUrl != null).toList();
    
    if (videoLayers.isNotEmpty) {
      _disposeVideoPlayer();
      _videoPlayerController = VideoPlayerController.network(videoLayers.first.mediaUrl!);
      _setupVideoPlayer();
    }
  }

  void _setupVideoPlayer() {
    if (_videoPlayerController == null) return;

    _videoPlayerController!.initialize().then((_) {
      totalDuration.value = _videoPlayerController!.value.duration.inMilliseconds.toDouble();
      _videoPlayerController!.addListener(_videoPlayerListener);
    });
  }

  void _videoPlayerListener() {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      currentPosition.value = _videoPlayerController!.value.position.inMilliseconds.toDouble();
      isPlaying.value = _videoPlayerController!.value.isPlaying;
      
      // Update timeline position
      timelineController.updatePlaybackPosition(currentPosition.value);
    }
  }

  void _disposeVideoPlayer() {
    if (_videoPlayerController != null) {
      _videoPlayerController!.removeListener(_videoPlayerListener);
      _videoPlayerController!.dispose();
      _videoPlayerController = null;
    }
  }

  // Playback Controls
  void play() {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      _videoPlayerController!.play();
      isPlaying.value = true;
    }
  }

  void pause() {
    if (_videoPlayerController != null) {
      _videoPlayerController!.pause();
      isPlaying.value = false;
    }
  }

  void togglePlayPause() {
    if (isPlaying.value) {
      pause();
    } else {
      play();
    }
  }

  void seekTo(double position) {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      final duration = Duration(milliseconds: position.toInt());
      _videoPlayerController!.seekTo(duration);
      currentPosition.value = position;
      timelineController.seekTo(position);
    }
  }

  void skipForward() {
    final newPosition = currentPosition.value + 5000; // Skip 5 seconds
    if (newPosition <= totalDuration.value) {
      seekTo(newPosition);
    }
  }

  void skipBackward() {
    final newPosition = currentPosition.value - 5000; // Back 5 seconds
    if (newPosition >= 0) {
      seekTo(newPosition);
    } else {
      seekTo(0);
    }
  }

  // Layer Management
  void addLayer(LayerModel layer) {
    layers.add(layer);
    layerController.addLayer(layer);
    timelineController.addLayerToTimeline(layer);
    
    if (layer.type == LayerType.video) {
      _initializeVideoPlayer();
    }
  }

  void removeLayer(String layerId) {
    layers.removeWhere((layer) => layer.id == layerId);
    layerController.removeLayer(layerId);
    timelineController.removeLayerFromTimeline(layerId);
    
    if (selectedLayer.value?.id == layerId) {
      selectedLayer.value = null;
    }
  }

  void selectLayer(LayerModel layer) {
    selectedLayer.value = layer;
    layerController.selectLayer(layer);
  }

  void updateLayer(LayerModel updatedLayer) {
    final index = layers.indexWhere((layer) => layer.id == updatedLayer.id);
    if (index != -1) {
      layers[index] = updatedLayer;
      layerController.updateLayer(updatedLayer);
      timelineController.updateLayerInTimeline(updatedLayer);
      
      if (selectedLayer.value?.id == updatedLayer.id) {
        selectedLayer.value = updatedLayer;
      }
    }
  }

  void reorderLayers(int oldIndex, int newIndex) {
    if (oldIndex != newIndex) {
      final layer = layers.removeAt(oldIndex);
      layers.insert(newIndex, layer);
      
      // Update z-index
      for (int i = 0; i < layers.length; i++) {
        layers[i].zIndex = i;
      }
      
      layerController.reorderLayers(oldIndex, newIndex);
    }
  }

  void bringLayerToFront(String layerId) {
    final layerIndex = layers.indexWhere((layer) => layer.id == layerId);
    if (layerIndex != -1 && layerIndex < layers.length - 1) {
      reorderLayers(layerIndex, layers.length - 1);
    }
  }

  void sendLayerToBack(String layerId) {
    final layerIndex = layers.indexWhere((layer) => layer.id == layerId);
    if (layerIndex > 0) {
      reorderLayers(layerIndex, 0);
    }
  }

  void bringLayerForward(String layerId) {
    final layerIndex = layers.indexWhere((layer) => layer.id == layerId);
    if (layerIndex != -1 && layerIndex < layers.length - 1) {
      reorderLayers(layerIndex, layerIndex + 1);
    }
  }

  void sendLayerBackward(String layerId) {
    final layerIndex = layers.indexWhere((layer) => layer.id == layerId);
    if (layerIndex > 0) {
      reorderLayers(layerIndex, layerIndex - 1);
    }
  }

  // Video Transformations
  Future<void> splitVideo(String layerId, double position) async {
    try {
      isLoading.value = true;
      final layer = layers.firstWhere((l) => l.id == layerId);
      
      if (layer.type == LayerType.video && layer.mediaUrl != null) {
        final result = await _videoProcessingService.splitVideo(
          layer.mediaUrl!, 
          position
        );
        
        // Create two new layers from the split
        final layer1 = layer.copyWith(
          id: const Uuid().v4(),
          name: '${layer.name} (Part 1)',
          mediaUrl: result['part1'],
          endTime: layer.startTime + position,
        );
        
        final layer2 = layer.copyWith(
          id: const Uuid().v4(),
          name: '${layer.name} (Part 2)',
          mediaUrl: result['part2'],
          startTime: layer.startTime + position,
        );
        
        // Remove original and add split layers
        removeLayer(layerId);
        addLayer(layer1);
        addLayer(layer2);
        
        Get.snackbar('Success', 'Video split successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to split video: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> trimVideo(String layerId, double startTime, double endTime) async {
    try {
      isLoading.value = true;
      final layer = layers.firstWhere((l) => l.id == layerId);
      
      if (layer.type == LayerType.video && layer.mediaUrl != null) {
        final trimmedUrl = await _videoProcessingService.trimVideo(
          layer.mediaUrl!, 
          startTime, 
          endTime
        );
        
        final updatedLayer = layer.copyWith(
          mediaUrl: trimmedUrl,
          startTime: layer.startTime + startTime,
          endTime: layer.startTime + endTime,
        );
        
        updateLayer(updatedLayer);
        Get.snackbar('Success', 'Video trimmed successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to trim video: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cropVideo(String layerId, Map<String, double> dimensions) async {
    try {
      isLoading.value = true;
      final layer = layers.firstWhere((l) => l.id == layerId);
      
      if (layer.type == LayerType.video && layer.mediaUrl != null) {
        final croppedUrl = await _videoProcessingService.cropVideo(
          layer.mediaUrl!, 
          dimensions
        );
        
        final updatedLayer = layer.copyWith(mediaUrl: croppedUrl);
        updateLayer(updatedLayer);
        Get.snackbar('Success', 'Video cropped successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to crop video: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> rotateVideo(String layerId, double angle) async {
    try {
      isLoading.value = true;
      final layer = layers.firstWhere((l) => l.id == layerId);
      
      if ((layer.type == LayerType.video || layer.type == LayerType.image) && layer.mediaUrl != null) {
        final rotatedUrl = await _videoProcessingService.rotateVideo(
          layer.mediaUrl!, 
          angle
        );
        
        final updatedLayer = layer.copyWith(mediaUrl: rotatedUrl);
        updateLayer(updatedLayer);
        Get.snackbar('Success', 'Media rotated successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to rotate media: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> flipVideo(String layerId, {bool horizontal = false, bool vertical = false}) async {
    try {
      isLoading.value = true;
      final layer = layers.firstWhere((l) => l.id == layerId);
      
      if ((layer.type == LayerType.video || layer.type == LayerType.image) && layer.mediaUrl != null) {
        final flippedUrl = await _videoProcessingService.flipVideo(
          layer.mediaUrl!, 
          horizontal: horizontal,
          vertical: vertical
        );
        
        final updatedLayer = layer.copyWith(mediaUrl: flippedUrl);
        updateLayer(updatedLayer);
        Get.snackbar('Success', 'Media flipped successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to flip media: $error');
    } finally {
      isLoading.value = false;
    }
  }

  void changeSpeed(String layerId, double speedFactor) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(speed: speedFactor);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  // Color Adjustments
  void adjustBrightness(String layerId, double brightness) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(brightness: brightness);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  void adjustContrast(String layerId, double contrast) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(contrast: contrast);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  void adjustSaturation(String layerId, double saturation) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(saturation: saturation);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  void adjustHue(String layerId, double hue) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(hue: hue);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  void adjustSharpness(String layerId, double sharpness) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(sharpness: sharpness);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  void adjustVignette(String layerId, double vignette) {
    final layer = layers.firstWhere((l) => l.id == layerId);
    final updatedProperties = layer.properties.copyWith(vignette: vignette);
    final updatedLayer = layer.copyWith(properties: updatedProperties);
    updateLayer(updatedLayer);
  }

  // UI Controls
  void toggleFullscreen() {
    isFullscreen.value = !isFullscreen.value;
  }

  void toggleTimeline() {
    showTimeline.value = !showTimeline.value;
  }

  void toggleLayersPanel() {
    showLayersPanel.value = !showLayersPanel.value;
  }

  void togglePropertiesPanel() {
    showPropertiesPanel.value = !showPropertiesPanel.value;
  }

  void setCurrentTool(String tool) {
    currentTool.value = tool;
  }

  // Import Media
  Future<void> importMedia() async {
    // This will be handled by MediaController
    // Just trigger the import dialog
    Get.find<MediaController>().showImportDialog();
  }

  // Undo/Redo functionality
  final List<String> _history = [];
  int _historyIndex = -1;
  final int _maxHistorySize = 50;

  void _saveState() {
    if (currentProject.value != null) {
      final state = jsonEncode(currentProject.value!.toJson());
      
      // Remove any future states if we're not at the end
      if (_historyIndex < _history.length - 1) {
        _history.removeRange(_historyIndex + 1, _history.length);
      }
      
      _history.add(state);
      
      // Limit history size
      if (_history.length > _maxHistorySize) {
        _history.removeAt(0);
      } else {
        _historyIndex++;
      }
    }
  }

  bool canUndo() {
    return _historyIndex > 0;
  }

  bool canRedo() {
    return _historyIndex < _history.length - 1;
  }

  void undo() {
    if (canUndo()) {
      _historyIndex--;
      _loadStateFromHistory();
    }
  }

  void redo() {
    if (canRedo()) {
      _historyIndex++;
      _loadStateFromHistory();
    }
  }

  void _loadStateFromHistory() {
    if (_historyIndex >= 0 && _historyIndex < _history.length) {
      final stateJson = jsonDecode(_history[_historyIndex]);
      final project = VideoProjectModel.fromJson(stateJson);
      
      currentProject.value = project;
      layers.assignAll(project.layers);
      timelineController.loadProject(project);
      layerController.loadLayers(project.layers);
    }
  }
}
