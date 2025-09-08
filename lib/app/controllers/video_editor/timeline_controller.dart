import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/video_project_model.dart';
import '../../data/models/layer_model.dart';
import '../../utils/constants/app_constants.dart';

class TimelineController extends GetxController {
  // Timeline properties
  RxDouble totalDuration = 0.0.obs;
  RxDouble currentPosition = 0.0.obs;
  RxDouble zoomLevel = 1.0.obs;
  RxDouble scrollOffset = 0.0.obs;
  RxBool isSnappingEnabled = true.obs;
  RxBool isDragging = false.obs;

  // Timeline tracks
  RxList<TimelineTrack> tracks = <TimelineTrack>[].obs;
  RxMap<String, LayerModel> timelineLayers = <String, LayerModel>{}.obs;

  // Selection and editing
  RxSet<String> selectedLayerIds = <String>{}.obs;
  Rx<LayerModel?> draggingLayer = Rx<LayerModel?>(null);
  RxDouble dragStartPosition = 0.0.obs;

  // Playback
  RxBool isPlaying = false.obs;
  RxBool isLooping = false.obs;
  RxDouble playbackSpeed = 1.0.obs;

  // UI dimensions
  final double pixelsPerSecond = 100.0; // Base pixels per second
  final double minTrackHeight = 40.0;
  final double maxTrackHeight = 80.0;
  final double trackPadding = 4.0;

  @override
  void onInit() {
    super.onInit();
    _setupDefaultTracks();
    
    // Listen to zoom changes
    zoomLevel.listen((level) {
      _updateTimelineScale();
    });
  }

  void _setupDefaultTracks() {
    tracks.addAll([
      TimelineTrack(
        id: 'video_track',
        name: 'Video',
        type: TrackType.video,
        height: 60.0,
        color: Colors.blue,
      ),
      TimelineTrack(
        id: 'audio_track',
        name: 'Audio',
        type: TrackType.audio,
        height: 50.0,
        color: Colors.green,
      ),
      TimelineTrack(
        id: 'text_track',
        name: 'Text',
        type: TrackType.text,
        height: 45.0,
        color: Colors.orange,
      ),
      TimelineTrack(
        id: 'effect_track',
        name: 'Effects',
        type: TrackType.effect,
        height: 40.0,
        color: Colors.purple,
      ),
    ]);
  }

  void _updateTimelineScale() {
    // Update UI when zoom level changes
    update();
  }

  // Project management
  void loadProject(VideoProjectModel project) {
    totalDuration.value = project.timeline?.totalDuration ?? 0.0;
    currentPosition.value = project.timeline?.currentPosition ?? 0.0;
    
    // Load layers into timeline
    timelineLayers.clear();
    for (final layer in project.layers) {
      timelineLayers[layer.id] = layer;
    }
    
    _assignLayersToTracks();
  }

  void reset() {
    totalDuration.value = 0.0;
    currentPosition.value = 0.0;
    zoomLevel.value = 1.0;
    scrollOffset.value = 0.0;
    timelineLayers.clear();
    selectedLayerIds.clear();
    
    for (var track in tracks) {
      track.layers.clear();
    }
  }

  Map<String, dynamic> getTimelineData() {
    return {
      'totalDuration': totalDuration.value,
      'currentPosition': currentPosition.value,
      'zoom': zoomLevel.value,
      'tracks': tracks.map((t) => t.toJson()).toList(),
    };
  }

  // Layer management
  void addLayerToTimeline(LayerModel layer) {
    timelineLayers[layer.id] = layer;
    _assignLayerToTrack(layer);
    _updateTotalDuration();
  }

  void removeLayerFromTimeline(String layerId) {
    timelineLayers.remove(layerId);
    
    // Remove from tracks
    for (var track in tracks) {
      track.layers.removeWhere((l) => l.id == layerId);
    }
    
    selectedLayerIds.remove(layerId);
    _updateTotalDuration();
  }

  void updateLayerInTimeline(LayerModel layer) {
    timelineLayers[layer.id] = layer;
    
    // Update in tracks
    for (var track in tracks) {
      final index = track.layers.indexWhere((l) => l.id == layer.id);
      if (index != -1) {
        track.layers[index] = layer;
        break;
      }
    }
    
    _updateTotalDuration();
  }

  void _assignLayersToTracks() {
    // Clear existing assignments
    for (var track in tracks) {
      track.layers.clear();
    }
    
    // Assign layers to appropriate tracks
    for (var layer in timelineLayers.values) {
      _assignLayerToTrack(layer);
    }
  }

  void _assignLayerToTrack(LayerModel layer) {
    String? targetTrackId;
    
    switch (layer.type) {
      case LayerType.video:
      case LayerType.image:
        targetTrackId = 'video_track';
        break;
      case LayerType.audio:
        targetTrackId = 'audio_track';
        break;
      case LayerType.text:
        targetTrackId = 'text_track';
        break;
      case LayerType.effect:
      case LayerType.sticker:
        targetTrackId = 'effect_track';
        break;
      default:
        targetTrackId = 'video_track';
    }
    
    final track = tracks.firstWhere((t) => t.id == targetTrackId);
    if (!track.layers.any((l) => l.id == layer.id)) {
      track.layers.add(layer);
    }
  }

  void _updateTotalDuration() {
    double maxDuration = 0.0;
    for (var layer in timelineLayers.values) {
      final layerEnd = layer.startTime + (layer.endTime - layer.startTime);
      if (layerEnd > maxDuration) {
        maxDuration = layerEnd;
      }
    }
    totalDuration.value = maxDuration;
  }

  // Playback controls
  void play() {
    isPlaying.value = true;
  }

  void pause() {
    isPlaying.value = false;
  }

  void stop() {
    isPlaying.value = false;
    currentPosition.value = 0.0;
  }

  void seekTo(double position) {
    currentPosition.value = position.clamp(0.0, totalDuration.value);
  }

  void updatePlaybackPosition(double position) {
    currentPosition.value = position;
    
    // Auto-scroll timeline if needed
    _autoScrollToPosition(position);
  }

  void _autoScrollToPosition(double position) {
    final timelineWidth = Get.width * 0.7; // Approximate timeline width
    final positionX = positionToPixels(position);
    final viewportStart = scrollOffset.value;
    final viewportEnd = viewportStart + timelineWidth;
    
    if (positionX < viewportStart || positionX > viewportEnd) {
      scrollOffset.value = (positionX - timelineWidth / 2).clamp(0.0, double.infinity);
    }
  }

  // Zoom and scroll
  void zoomIn() {
    zoomLevel.value = (zoomLevel.value * 1.2).clamp(AppConstants.minZoom, AppConstants.maxZoom);
  }

  void zoomOut() {
    zoomLevel.value = (zoomLevel.value / 1.2).clamp(AppConstants.minZoom, AppConstants.maxZoom);
  }

  void zoomToFit() {
    if (totalDuration.value > 0) {
      final timelineWidth = Get.width * 0.7;
      zoomLevel.value = (timelineWidth / (totalDuration.value * pixelsPerSecond)).clamp(0.1, 5.0);
      scrollOffset.value = 0.0;
    }
  }

  void scroll(double delta) {
    scrollOffset.value = (scrollOffset.value + delta).clamp(0.0, double.infinity);
  }

  // Selection
  void selectLayer(String layerId) {
    selectedLayerIds.clear();
    selectedLayerIds.add(layerId);
  }

  void addToSelection(String layerId) {
    selectedLayerIds.add(layerId);
  }

  void removeFromSelection(String layerId) {
    selectedLayerIds.remove(layerId);
  }

  void clearSelection() {
    selectedLayerIds.clear();
  }

  bool isLayerSelected(String layerId) {
    return selectedLayerIds.contains(layerId);
  }

  // Drag and drop
  void startDragging(LayerModel layer, double startPosition) {
    draggingLayer.value = layer;
    dragStartPosition.value = startPosition;
    isDragging.value = true;
  }

  void updateDrag(double currentPosition) {
    if (draggingLayer.value != null) {
      final delta = currentPosition - dragStartPosition.value;
      final newStartTime = (draggingLayer.value!.startTime + pixelsToTime(delta))
          .clamp(0.0, totalDuration.value);
      
      // Apply snapping if enabled
      final snappedTime = isSnappingEnabled.value ? _snapToGrid(newStartTime) : newStartTime;
      
      final duration = draggingLayer.value!.endTime - draggingLayer.value!.startTime;
      final updatedLayer = draggingLayer.value!.copyWith(
        startTime: snappedTime,
        endTime: snappedTime + duration,
      );
      
      updateLayerInTimeline(updatedLayer);
    }
  }

  void endDragging() {
    draggingLayer.value = null;
    isDragging.value = false;
  }

  // Snapping
  double _snapToGrid(double time) {
    final snapInterval = 0.5; // Snap to 0.5 second intervals
    return (time / snapInterval).round() * snapInterval;
  }

  void toggleSnapping() {
    isSnappingEnabled.value = !isSnappingEnabled.value;
  }

  // Utility functions
  double timeToPixels(double time) {
    return time * pixelsPerSecond * zoomLevel.value;
  }

  double pixelsToTime(double pixels) {
    return pixels / (pixelsPerSecond * zoomLevel.value);
  }

  double positionToPixels(double position) {
    return timeToPixels(position);
  }

  double pixelsToPosition(double pixels) {
    return pixelsToTime(pixels);
  }

  // Layer operations
  void splitLayerAt(String layerId, double position) {
    final layer = timelineLayers[layerId];
    if (layer == null) return;

    final splitTime = layer.startTime + position;
    if (splitTime <= layer.startTime || splitTime >= layer.endTime) return;

    // Create two new layers
    final layer1 = layer.copyWith(
      id: '${layer.id}_part1',
      endTime: splitTime,
    );

    final layer2 = layer.copyWith(
      id: '${layer.id}_part2',
      startTime: splitTime,
    );

    // Remove original and add split layers
    removeLayerFromTimeline(layerId);
    addLayerToTimeline(layer1);
    addLayerToTimeline(layer2);
  }

  void trimLayer(String layerId, double newStartTime, double newEndTime) {
    final layer = timelineLayers[layerId];
    if (layer == null) return;

    final trimmedLayer = layer.copyWith(
      startTime: newStartTime.clamp(0.0, layer.endTime),
      endTime: newEndTime.clamp(layer.startTime, totalDuration.value),
    );

    updateLayerInTimeline(trimmedLayer);
  }

  void duplicateLayer(String layerId) {
    final layer = timelineLayers[layerId];
    if (layer == null) return;

    final duplicatedLayer = layer.copyWith(
      id: '${layer.id}_copy',
      startTime: layer.endTime,
      endTime: layer.endTime + (layer.endTime - layer.startTime),
    );

    addLayerToTimeline(duplicatedLayer);
  }

  // Track management
  void addTrack(TrackType type) {
    final newTrack = TimelineTrack(
      id: 'track_${tracks.length}',
      name: '${type.name.capitalize} ${tracks.length + 1}',
      type: type,
      height: minTrackHeight,
      color: _getTrackColor(type),
    );
    
    tracks.add(newTrack);
  }

  void removeTrack(String trackId) {
    if (tracks.length > 1) {
      final track = tracks.firstWhere((t) => t.id == trackId);
      
      // Reassign layers to other tracks
      for (var layer in track.layers) {
        _assignLayerToTrack(layer);
      }
      
      tracks.removeWhere((t) => t.id == trackId);
    }
  }

  void toggleTrackMute(String trackId) {
    final track = tracks.firstWhere((t) => t.id == trackId);
    track.isMuted = !track.isMuted;
    tracks.refresh();
  }

  void toggleTrackLock(String trackId) {
    final track = tracks.firstWhere((t) => t.id == trackId);
    track.isLocked = !track.isLocked;
    tracks.refresh();
  }

  Color _getTrackColor(TrackType type) {
    switch (type) {
      case TrackType.video:
        return Colors.blue;
      case TrackType.audio:
        return Colors.green;
      case TrackType.text:
        return Colors.orange;
      case TrackType.effect:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // Keyboard shortcuts
  void handleKeyPress(String key) {
    switch (key) {
      case 'space':
        isPlaying.value ? pause() : play();
        break;
      case 'home':
        seekTo(0);
        break;
      case 'end':
        seekTo(totalDuration.value);
        break;
      case 'left':
        seekTo((currentPosition.value - 1).clamp(0, totalDuration.value));
        break;
      case 'right':
        seekTo((currentPosition.value + 1).clamp(0, totalDuration.value));
        break;
      case 'plus':
        zoomIn();
        break;
      case 'minus':
        zoomOut();
        break;
      case 'delete':
        _deleteSelectedLayers();
        break;
    }
  }

  void _deleteSelectedLayers() {
    for (var layerId in selectedLayerIds) {
      removeLayerFromTimeline(layerId);
    }
    clearSelection();
  }
}

// Timeline track model
class TimelineTrack {
  final String id;
  String name;
  TrackType type;
  double height;
  Color color;
  bool isLocked;
  bool isMuted;
  bool isVisible;
  List<LayerModel> layers;

  TimelineTrack({
    required this.id,
    required this.name,
    required this.type,
    required this.height,
    required this.color,
    this.isLocked = false,
    this.isMuted = false,
    this.isVisible = true,
    List<LayerModel>? layers,
  }) : layers = layers ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'height': height,
      'isLocked': isLocked,
      'isMuted': isMuted,
      'isVisible': isVisible,
    };
  }
}

enum TrackType { video, audio, text, effect }

extension StringExtension on String {
  String get capitalize {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
