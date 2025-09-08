import 'package:uuid/uuid.dart';
import 'slide_model.dart';

class TemplateModel {
  String id;
  String name;
  String description;
  String category;
  List<String> tags;
  String thumbnail;
  String? previewVideo;
  bool isPremium;
  bool isActive;
  String createdBy;
  TemplateSettings settings;
  List<SlideModel> slides;
  TemplateAudio audio;
  TemplateGlobalSettings globalSettings;
  TemplateUsage usage;
  TemplateMetadata metadata;
  DateTime createdAt;
  DateTime updatedAt;

  TemplateModel({
    String? id,
    required this.name,
    this.description = '',
    required this.category,
    this.tags = const [],
    required this.thumbnail,
    this.previewVideo,
    this.isPremium = false,
    this.isActive = true,
    required this.createdBy,
    TemplateSettings? settings,
    this.slides = const [],
    TemplateAudio? audio,
    TemplateGlobalSettings? globalSettings,
    TemplateUsage? usage,
    TemplateMetadata? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) :
    id = id ?? const Uuid().v4(),
    settings = settings ?? TemplateSettings(),
    audio = audio ?? TemplateAudio(),
    globalSettings = globalSettings ?? TemplateGlobalSettings(),
    usage = usage ?? TemplateUsage(),
    metadata = metadata ?? TemplateMetadata(),
    createdAt = createdAt ?? DateTime.now(),
    updatedAt = updatedAt ?? DateTime.now();

  factory TemplateModel.fromJson(Map<String, dynamic> json) {
    return TemplateModel(
      id: json['id'] ?? json['_id'],
      name: json['name'],
      description: json['description'] ?? '',
      category: json['category'],
      tags: List<String>.from(json['tags'] ?? []),
      thumbnail: json['thumbnail'],
      previewVideo: json['previewVideo'],
      isPremium: json['isPremium'] ?? false,
      isActive: json['isActive'] ?? true,
      createdBy: json['createdBy'],
      settings: json['settings'] != null
          ? TemplateSettings.fromJson(json['settings'])
          : TemplateSettings(),
      slides: json['slides'] != null
          ? (json['slides'] as List).map((s) => SlideModel.fromJson(s)).toList()
          : [],
      audio: json['audio'] != null
          ? TemplateAudio.fromJson(json['audio'])
          : TemplateAudio(),
      globalSettings: json['globalSettings'] != null
          ? TemplateGlobalSettings.fromJson(json['globalSettings'])
          : TemplateGlobalSettings(),
      usage: json['usage'] != null
          ? TemplateUsage.fromJson(json['usage'])
          : TemplateUsage(),
      metadata: json['metadata'] != null
          ? TemplateMetadata.fromJson(json['metadata'])
          : TemplateMetadata(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'tags': tags,
      'thumbnail': thumbnail,
      'previewVideo': previewVideo,
      'isPremium': isPremium,
      'isActive': isActive,
      'createdBy': createdBy,
      'settings': settings.toJson(),
      'slides': slides.map((s) => s.toJson()).toList(),
      'audio': audio.toJson(),
      'globalSettings': globalSettings.toJson(),
      'usage': usage.toJson(),
      'metadata': metadata.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  double get totalDuration {
    return slides.fold(0.0, (sum, slide) => sum + slide.duration);
  }

  int get totalLayers {
    return slides.fold(0, (sum, slide) => sum + slide.layers.length);
  }

  TemplateModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    List<String>? tags,
    String? thumbnail,
    String? previewVideo,
    bool? isPremium,
    bool? isActive,
    String? createdBy,
    TemplateSettings? settings,
    List<SlideModel>? slides,
    TemplateAudio? audio,
    TemplateGlobalSettings? globalSettings,
    TemplateUsage? usage,
    TemplateMetadata? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TemplateModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      thumbnail: thumbnail ?? this.thumbnail,
      previewVideo: previewVideo ?? this.previewVideo,
      isPremium: isPremium ?? this.isPremium,
      isActive: isActive ?? this.isActive,
      createdBy: createdBy ?? this.createdBy,
      settings: settings ?? this.settings,
      slides: slides ?? this.slides,
      audio: audio ?? this.audio,
      globalSettings: globalSettings ?? this.globalSettings,
      usage: usage ?? this.usage,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class TemplateSettings {
  int width;
  int height;
  int fps;
  String backgroundColor;

  TemplateSettings({
    this.width = 1920,
    this.height = 1080,
    this.fps = 30,
    this.backgroundColor = '#000000',
  });

  factory TemplateSettings.fromJson(Map<String, dynamic> json) {
    return TemplateSettings(
      width: json['width'] ?? 1920,
      height: json['height'] ?? 1080,
      fps: json['fps'] ?? 30,
      backgroundColor: json['backgroundColor'] ?? '#000000',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'fps': fps,
      'backgroundColor': backgroundColor,
    };
  }
}

class TemplateAudio {
  List<BackgroundMusic> backgroundMusic;
  List<SoundEffect> soundEffects;

  TemplateAudio({
    this.backgroundMusic = const [],
    this.soundEffects = const [],
  });

  factory TemplateAudio.fromJson(Map<String, dynamic> json) {
    return TemplateAudio(
      backgroundMusic: json['backgroundMusic'] != null
          ? (json['backgroundMusic'] as List)
              .map((b) => BackgroundMusic.fromJson(b))
              .toList()
          : [],
      soundEffects: json['soundEffects'] != null
          ? (json['soundEffects'] as List)
              .map((s) => SoundEffect.fromJson(s))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'backgroundMusic': backgroundMusic.map((b) => b.toJson()).toList(),
      'soundEffects': soundEffects.map((s) => s.toJson()).toList(),
    };
  }
}

class BackgroundMusic {
  String url;
  String name;
  double startTime;
  double volume;
  double fadeIn;
  double fadeOut;
  bool loop;

  BackgroundMusic({
    required this.url,
    required this.name,
    this.startTime = 0,
    this.volume = 0.5,
    this.fadeIn = 0,
    this.fadeOut = 0,
    this.loop = false,
  });

  factory BackgroundMusic.fromJson(Map<String, dynamic> json) {
    return BackgroundMusic(
      url: json['url'],
      name: json['name'],
      startTime: (json['startTime'] as num?)?.toDouble() ?? 0,
      volume: (json['volume'] as num?)?.toDouble() ?? 0.5,
      fadeIn: (json['fadeIn'] as num?)?.toDouble() ?? 0,
      fadeOut: (json['fadeOut'] as num?)?.toDouble() ?? 0,
      loop: json['loop'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'name': name,
      'startTime': startTime,
      'volume': volume,
      'fadeIn': fadeIn,
      'fadeOut': fadeOut,
      'loop': loop,
    };
  }
}

class SoundEffect {
  String url;
  String name;
  double triggerTime;
  double volume;

  SoundEffect({
    required this.url,
    required this.name,
    required this.triggerTime,
    this.volume = 1.0,
  });

  factory SoundEffect.fromJson(Map<String, dynamic> json) {
    return SoundEffect(
      url: json['url'],
      name: json['name'],
      triggerTime: (json['triggerTime'] as num).toDouble(),
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'name': name,
      'triggerTime': triggerTime,
      'volume': volume,
    };
  }
}

class TemplateGlobalSettings {
  List<String> colorScheme;
  List<String> fontScheme;
  String animationStyle;
  String transitionStyle;

  TemplateGlobalSettings({
    this.colorScheme = const [],
    this.fontScheme = const [],
    this.animationStyle = 'smooth',
    this.transitionStyle = 'fade',
  });

  factory TemplateGlobalSettings.fromJson(Map<String, dynamic> json) {
    return TemplateGlobalSettings(
      colorScheme: List<String>.from(json['colorScheme'] ?? []),
      fontScheme: List<String>.from(json['fontScheme'] ?? []),
      animationStyle: json['animationStyle'] ?? 'smooth',
      transitionStyle: json['transitionStyle'] ?? 'fade',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'colorScheme': colorScheme,
      'fontScheme': fontScheme,
      'animationStyle': animationStyle,
      'transitionStyle': transitionStyle,
    };
  }
}

class TemplateUsage {
  int downloads;
  int views;
  int likes;
  TemplateRating rating;

  TemplateUsage({
    this.downloads = 0,
    this.views = 0,
    this.likes = 0,
    TemplateRating? rating,
  }) : rating = rating ?? TemplateRating();

  factory TemplateUsage.fromJson(Map<String, dynamic> json) {
    return TemplateUsage(
      downloads: json['downloads'] ?? 0,
      views: json['views'] ?? 0,
      likes: json['likes'] ?? 0,
      rating: json['rating'] != null
          ? TemplateRating.fromJson(json['rating'])
          : TemplateRating(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'downloads': downloads,
      'views': views,
      'likes': likes,
      'rating': rating.toJson(),
    };
  }
}

class TemplateRating {
  double average;
  int count;

  TemplateRating({
    this.average = 0.0,
    this.count = 0,
  });

  factory TemplateRating.fromJson(Map<String, dynamic> json) {
    return TemplateRating(
      average: (json['average'] as num?)?.toDouble() ?? 0.0,
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'average': average,
      'count': count,
    };
  }
}

class TemplateMetadata {
  double? totalDuration;
  int? slideCount;
  int? layerCount;
  int? fileSize;

  TemplateMetadata({
    this.totalDuration,
    this.slideCount,
    this.layerCount,
    this.fileSize,
  });

  factory TemplateMetadata.fromJson(Map<String, dynamic> json) {
    return TemplateMetadata(
      totalDuration: (json['totalDuration'] as num?)?.toDouble(),
      slideCount: json['slideCount'],
      layerCount: json['layerCount'],
      fileSize: json['fileSize'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalDuration': totalDuration,
      'slideCount': slideCount,
      'layerCount': layerCount,
      'fileSize': fileSize,
    };
  }
}
