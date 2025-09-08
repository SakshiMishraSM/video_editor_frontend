import 'package:uuid/uuid.dart';

enum LayerType {
  video,
  audio,
  image,
  text,
  sticker,
  effect,
  background,
  placeholder
}

class LayerModel {
  String id;
  LayerType type;
  String name;
  String? mediaUrl;
  double startTime;
  double endTime;
  int zIndex;
  bool visible;
  bool locked;
  double opacity;
  LayerTransform transform;
  LayerProperties properties;
  LayerMetadata? metadata;
  bool isPlaceholder;
  PlaceholderType? placeholderType;
  String? placeholderText;

  LayerModel({
    String? id,
    required this.type,
    required this.name,
    this.mediaUrl,
    this.startTime = 0,
    this.endTime = 5,
    this.zIndex = 0,
    this.visible = true,
    this.locked = false,
    this.opacity = 1.0,
    LayerTransform? transform,
    LayerProperties? properties,
    this.metadata,
    this.isPlaceholder = false,
    this.placeholderType,
    this.placeholderText,
  }) : 
    id = id ?? const Uuid().v4(),
    transform = transform ?? LayerTransform(),
    properties = properties ?? LayerProperties();

  factory LayerModel.fromJson(Map<String, dynamic> json) {
    return LayerModel(
      id: json['id'],
      type: LayerType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LayerType.video,
      ),
      name: json['name'],
      mediaUrl: json['mediaUrl'],
      startTime: (json['startTime'] as num?)?.toDouble() ?? 0,
      endTime: (json['endTime'] as num?)?.toDouble() ?? 5,
      zIndex: json['zIndex'] ?? 0,
      visible: json['visible'] ?? true,
      locked: json['locked'] ?? false,
      opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
      transform: json['transform'] != null 
        ? LayerTransform.fromJson(json['transform'])
        : LayerTransform(),
      properties: json['properties'] != null
        ? LayerProperties.fromJson(json['properties'])
        : LayerProperties(),
      metadata: json['metadata'] != null
        ? LayerMetadata.fromJson(json['metadata'])
        : null,
      isPlaceholder: json['isPlaceholder'] ?? false,
      placeholderType: json['placeholderType'] != null
        ? PlaceholderType.values.firstWhere(
            (e) => e.name == json['placeholderType'],
            orElse: () => PlaceholderType.image,
          )
        : null,
      placeholderText: json['placeholderText'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'name': name,
      'mediaUrl': mediaUrl,
      'startTime': startTime,
      'endTime': endTime,
      'zIndex': zIndex,
      'visible': visible,
      'locked': locked,
      'opacity': opacity,
      'transform': transform.toJson(),
      'properties': properties.toJson(),
      'metadata': metadata?.toJson(),
      'isPlaceholder': isPlaceholder,
      'placeholderType': placeholderType?.name,
      'placeholderText': placeholderText,
    };
  }

  LayerModel copyWith({
    String? id,
    LayerType? type,
    String? name,
    String? mediaUrl,
    double? startTime,
    double? endTime,
    int? zIndex,
    bool? visible,
    bool? locked,
    double? opacity,
    LayerTransform? transform,
    LayerProperties? properties,
    LayerMetadata? metadata,
    bool? isPlaceholder,
    PlaceholderType? placeholderType,
    String? placeholderText,
  }) {
    return LayerModel(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      zIndex: zIndex ?? this.zIndex,
      visible: visible ?? this.visible,
      locked: locked ?? this.locked,
      opacity: opacity ?? this.opacity,
      transform: transform ?? this.transform,
      properties: properties ?? this.properties,
      metadata: metadata ?? this.metadata,
      isPlaceholder: isPlaceholder ?? this.isPlaceholder,
      placeholderType: placeholderType ?? this.placeholderType,
      placeholderText: placeholderText ?? this.placeholderText,
    );
  }
}

class LayerTransform {
  double x;
  double y;
  double width;
  double height;
  double rotation;
  double scaleX;
  double scaleY;
  double skewX;
  double skewY;

  LayerTransform({
    this.x = 0,
    this.y = 0,
    this.width = 100,
    this.height = 100,
    this.rotation = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.skewX = 0,
    this.skewY = 0,
  });

  factory LayerTransform.fromJson(Map<String, dynamic> json) {
    return LayerTransform(
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      width: (json['width'] as num?)?.toDouble() ?? 100,
      height: (json['height'] as num?)?.toDouble() ?? 100,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
      scaleX: (json['scaleX'] as num?)?.toDouble() ?? 1,
      scaleY: (json['scaleY'] as num?)?.toDouble() ?? 1,
      skewX: (json['skewX'] as num?)?.toDouble() ?? 0,
      skewY: (json['skewY'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'rotation': rotation,
      'scaleX': scaleX,
      'scaleY': scaleY,
      'skewX': skewX,
      'skewY': skewY,
    };
  }
}

class LayerProperties {
  // Video/Image properties
  double brightness;
  double contrast;
  double saturation;
  double hue;
  double blur;
  double speed;
  double volume;
  double sharpness;
  double vignette;

  // Text properties
  String? text;
  double fontSize;
  String fontFamily;
  String fontWeight;
  String fontStyle;
  String textAlign;
  String color;
  String? backgroundColor;
  TextStroke? stroke;
  TextShadow? shadow;

  // Animation properties
  List<LayerAnimation> animations;

  // Effect properties
  String? effectType;
  double effectIntensity;

  // Filter properties
  String? filterName;
  double filterIntensity;

  LayerProperties({
    this.brightness = 0,
    this.contrast = 0,
    this.saturation = 0,
    this.hue = 0,
    this.blur = 0,
    this.speed = 1,
    this.volume = 1,
    this.sharpness = 0,
    this.vignette = 0,
    this.text,
    this.fontSize = 24,
    this.fontFamily = 'Roboto',
    this.fontWeight = 'normal',
    this.fontStyle = 'normal',
    this.textAlign = 'center',
    this.color = '#FFFFFF',
    this.backgroundColor,
    this.stroke,
    this.shadow,
    this.animations = const [],
    this.effectType,
    this.effectIntensity = 1,
    this.filterName,
    this.filterIntensity = 1,
  });

  factory LayerProperties.fromJson(Map<String, dynamic> json) {
    return LayerProperties(
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 0,
      saturation: (json['saturation'] as num?)?.toDouble() ?? 0,
      hue: (json['hue'] as num?)?.toDouble() ?? 0,
      blur: (json['blur'] as num?)?.toDouble() ?? 0,
      speed: (json['speed'] as num?)?.toDouble() ?? 1,
      volume: (json['volume'] as num?)?.toDouble() ?? 1,
      sharpness: (json['sharpness'] as num?)?.toDouble() ?? 0,
      vignette: (json['vignette'] as num?)?.toDouble() ?? 0,
      text: json['text'],
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 24,
      fontFamily: json['fontFamily'] ?? 'Roboto',
      fontWeight: json['fontWeight'] ?? 'normal',
      fontStyle: json['fontStyle'] ?? 'normal',
      textAlign: json['textAlign'] ?? 'center',
      color: json['color'] ?? '#FFFFFF',
      backgroundColor: json['backgroundColor'],
      stroke: json['stroke'] != null ? TextStroke.fromJson(json['stroke']) : null,
      shadow: json['shadow'] != null ? TextShadow.fromJson(json['shadow']) : null,
      animations: json['animations'] != null
          ? (json['animations'] as List).map((a) => LayerAnimation.fromJson(a)).toList()
          : [],
      effectType: json['effectType'],
      effectIntensity: (json['effectIntensity'] as num?)?.toDouble() ?? 1,
      filterName: json['filterName'],
      filterIntensity: (json['filterIntensity'] as num?)?.toDouble() ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brightness': brightness,
      'contrast': contrast,
      'saturation': saturation,
      'hue': hue,
      'blur': blur,
      'speed': speed,
      'volume': volume,
      'sharpness': sharpness,
      'vignette': vignette,
      'text': text,
      'fontSize': fontSize,
      'fontFamily': fontFamily,
      'fontWeight': fontWeight,
      'fontStyle': fontStyle,
      'textAlign': textAlign,
      'color': color,
      'backgroundColor': backgroundColor,
      'stroke': stroke?.toJson(),
      'shadow': shadow?.toJson(),
      'animations': animations.map((a) => a.toJson()).toList(),
      'effectType': effectType,
      'effectIntensity': effectIntensity,
      'filterName': filterName,
      'filterIntensity': filterIntensity,
    };
  }
}

enum PlaceholderType { image, video, text, logo, audio }

class LayerMetadata {
  String? originalFilename;
  int? fileSize;
  String? mimeType;
  double? duration;
  Map<String, int>? dimensions;

  LayerMetadata({
    this.originalFilename,
    this.fileSize,
    this.mimeType,
    this.duration,
    this.dimensions,
  });

  factory LayerMetadata.fromJson(Map<String, dynamic> json) {
    return LayerMetadata(
      originalFilename: json['originalFilename'],
      fileSize: json['fileSize'],
      mimeType: json['mimeType'],
      duration: (json['duration'] as num?)?.toDouble(),
      dimensions: json['dimensions'] != null
          ? Map<String, int>.from(json['dimensions'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'originalFilename': originalFilename,
      'fileSize': fileSize,
      'mimeType': mimeType,
      'duration': duration,
      'dimensions': dimensions,
    };
  }
}

class LayerAnimation {
  String type;
  double duration;
  double delay;
  String easing;
  bool loop;
  Map<String, dynamic> properties;

  LayerAnimation({
    required this.type,
    required this.duration,
    this.delay = 0,
    this.easing = 'ease-in-out',
    this.loop = false,
    this.properties = const {},
  });

  factory LayerAnimation.fromJson(Map<String, dynamic> json) {
    return LayerAnimation(
      type: json['type'],
      duration: (json['duration'] as num).toDouble(),
      delay: (json['delay'] as num?)?.toDouble() ?? 0,
      easing: json['easing'] ?? 'ease-in-out',
      loop: json['loop'] ?? false,
      properties: Map<String, dynamic>.from(json['properties'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'duration': duration,
      'delay': delay,
      'easing': easing,
      'loop': loop,
      'properties': properties,
    };
  }
}

class TextStroke {
  String color;
  double width;

  TextStroke({required this.color, required this.width});

  factory TextStroke.fromJson(Map<String, dynamic> json) {
    return TextStroke(
      color: json['color'],
      width: (json['width'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'color': color,
      'width': width,
    };
  }
}

class TextShadow {
  String color;
  double blur;
  double offsetX;
  double offsetY;

  TextShadow({
    required this.color,
    required this.blur,
    required this.offsetX,
    required this.offsetY,
  });

  factory TextShadow.fromJson(Map<String, dynamic> json) {
    return TextShadow(
      color: json['color'],
      blur: (json['blur'] as num).toDouble(),
      offsetX: (json['offsetX'] as num).toDouble(),
      offsetY: (json['offsetY'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'color': color,
      'blur': blur,
      'offsetX': offsetX,
      'offsetY': offsetY,
    };
  }
}
