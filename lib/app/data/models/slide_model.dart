import 'package:uuid/uuid.dart';
import 'layer_model.dart';

class SlideModel {
  String id;
  String name;
  double duration;
  String? thumbnail;
  SlideBackground background;
  List<LayerModel> layers;
  List<SlideTransition> transitions;

  SlideModel({
    String? id,
    this.name = 'Slide',
    this.duration = 5.0,
    this.thumbnail,
    SlideBackground? background,
    this.layers = const [],
    this.transitions = const [],
  }) : 
    id = id ?? const Uuid().v4(),
    background = background ?? SlideBackground();

  factory SlideModel.fromJson(Map<String, dynamic> json) {
    return SlideModel(
      id: json['id'],
      name: json['name'] ?? 'Slide',
      duration: (json['duration'] as num).toDouble(),
      thumbnail: json['thumbnail'],
      background: json['background'] != null
          ? SlideBackground.fromJson(json['background'])
          : SlideBackground(),
      layers: json['layers'] != null
          ? (json['layers'] as List).map((l) => LayerModel.fromJson(l)).toList()
          : [],
      transitions: json['transitions'] != null
          ? (json['transitions'] as List).map((t) => SlideTransition.fromJson(t)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'duration': duration,
      'thumbnail': thumbnail,
      'background': background.toJson(),
      'layers': layers.map((l) => l.toJson()).toList(),
      'transitions': transitions.map((t) => t.toJson()).toList(),
    };
  }

  SlideModel copyWith({
    String? id,
    String? name,
    double? duration,
    String? thumbnail,
    SlideBackground? background,
    List<LayerModel>? layers,
    List<SlideTransition>? transitions,
  }) {
    return SlideModel(
      id: id ?? this.id,
      name: name ?? this.name,
      duration: duration ?? this.duration,
      thumbnail: thumbnail ?? this.thumbnail,
      background: background ?? this.background,
      layers: layers ?? this.layers,
      transitions: transitions ?? this.transitions,
    );
  }

  void addLayer(LayerModel layer) {
    layers.add(layer);
  }

  void removeLayer(String layerId) {
    layers.removeWhere((layer) => layer.id == layerId);
  }

  void reorderLayers(int oldIndex, int newIndex) {
    if (oldIndex >= 0 && oldIndex < layers.length &&
        newIndex >= 0 && newIndex < layers.length) {
      final layer = layers.removeAt(oldIndex);
      layers.insert(newIndex, layer);
      
      // Update z-index
      for (int i = 0; i < layers.length; i++) {
        layers[i].zIndex = i;
      }
    }
  }

  LayerModel? getLayerById(String layerId) {
    try {
      return layers.firstWhere((layer) => layer.id == layerId);
    } catch (e) {
      return null;
    }
  }
}

enum BackgroundType { color, image, video, gradient }

class SlideBackground {
  BackgroundType type;
  String value;
  double opacity;

  SlideBackground({
    this.type = BackgroundType.color,
    this.value = '#000000',
    this.opacity = 1.0,
  });

  factory SlideBackground.fromJson(Map<String, dynamic> json) {
    return SlideBackground(
      type: BackgroundType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BackgroundType.color,
      ),
      value: json['value'] ?? '#000000',
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'value': value,
      'opacity': opacity,
    };
  }
}

enum TransitionType { fade, slide, zoom, flip, cube, dissolve }

class SlideTransition {
  TransitionType type;
  double duration;
  String? direction;

  SlideTransition({
    this.type = TransitionType.fade,
    this.duration = 1.0,
    this.direction,
  });

  factory SlideTransition.fromJson(Map<String, dynamic> json) {
    return SlideTransition(
      type: TransitionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransitionType.fade,
      ),
      duration: (json['duration'] as num?)?.toDouble() ?? 1.0,
      direction: json['direction'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'duration': duration,
      'direction': direction,
    };
  }
}
