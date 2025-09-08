import 'package:uuid/uuid.dart';
import 'layer_model.dart';
import 'timeline_model.dart';

class VideoProjectModel {
  String id;
  String userId;
  String name;
  String description;
  String? templateId;
  VideoProjectSettings settings;
  List<LayerModel> layers;
  TimelineModel? timeline;
  ProjectStatus status;
  List<ExportInfo> exports;
  String? thumbnail;
  List<String> tags;
  bool isPublic;
  int views;
  int likes;
  int version;
  DateTime createdAt;
  DateTime updatedAt;

  VideoProjectModel({
    String? id,
    required this.userId,
    required this.name,
    this.description = '',
    this.templateId,
    VideoProjectSettings? settings,
    this.layers = const [],
    this.timeline,
    this.status = ProjectStatus.draft,
    this.exports = const [],
    this.thumbnail,
    this.tags = const [],
    this.isPublic = false,
    this.views = 0,
    this.likes = 0,
    this.version = 1,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : 
    id = id ?? const Uuid().v4(),
    settings = settings ?? VideoProjectSettings(),
    createdAt = createdAt ?? DateTime.now(),
    updatedAt = updatedAt ?? DateTime.now();

  factory VideoProjectModel.fromJson(Map<String, dynamic> json) {
    return VideoProjectModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'],
      name: json['name'],
      description: json['description'] ?? '',
      templateId: json['templateId'],
      settings: json['settings'] != null
          ? VideoProjectSettings.fromJson(json['settings'])
          : VideoProjectSettings(),
      layers: json['layers'] != null
          ? (json['layers'] as List).map((l) => LayerModel.fromJson(l)).toList()
          : [],
      timeline: json['timeline'] != null
          ? TimelineModel.fromJson(json['timeline'])
          : null,
      status: ProjectStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ProjectStatus.draft,
      ),
      exports: json['exports'] != null
          ? (json['exports'] as List).map((e) => ExportInfo.fromJson(e)).toList()
          : [],
      thumbnail: json['thumbnail'],
      tags: List<String>.from(json['tags'] ?? []),
      isPublic: json['isPublic'] ?? false,
      views: json['views'] ?? 0,
      likes: json['likes'] ?? 0,
      version: json['version'] ?? 1,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'templateId': templateId,
      'settings': settings.toJson(),
      'layers': layers.map((l) => l.toJson()).toList(),
      'timeline': timeline?.toJson(),
      'status': status.name,
      'exports': exports.map((e) => e.toJson()).toList(),
      'thumbnail': thumbnail,
      'tags': tags,
      'isPublic': isPublic,
      'views': views,
      'likes': likes,
      'version': version,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  VideoProjectModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    String? templateId,
    VideoProjectSettings? settings,
    List<LayerModel>? layers,
    TimelineModel? timeline,
    ProjectStatus? status,
    List<ExportInfo>? exports,
    String? thumbnail,
    List<String>? tags,
    bool? isPublic,
    int? views,
    int? likes,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VideoProjectModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      templateId: templateId ?? this.templateId,
      settings: settings ?? this.settings,
      layers: layers ?? this.layers,
      timeline: timeline ?? this.timeline,
      status: status ?? this.status,
      exports: exports ?? this.exports,
      thumbnail: thumbnail ?? this.thumbnail,
      tags: tags ?? this.tags,
      isPublic: isPublic ?? this.isPublic,
      views: views ?? this.views,
      likes: likes ?? this.likes,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get totalDuration {
    if (layers.isEmpty) return 0.0;
    return layers
        .map((layer) => layer.endTime)
        .reduce((a, b) => a > b ? a : b);
  }

  String get formattedDuration {
    final duration = totalDuration;
    final minutes = (duration / 60).floor();
    final seconds = (duration % 60).floor();
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }
}

class VideoProjectSettings {
  int width;
  int height;
  int fps;
  double duration;
  String backgroundColor;

  VideoProjectSettings({
    this.width = 1920,
    this.height = 1080,
    this.fps = 30,
    this.duration = 0.0,
    this.backgroundColor = '#000000',
  });

  factory VideoProjectSettings.fromJson(Map<String, dynamic> json) {
    return VideoProjectSettings(
      width: json['width'] ?? 1920,
      height: json['height'] ?? 1080,
      fps: json['fps'] ?? 30,
      duration: (json['duration'] as num?)?.toDouble() ?? 0.0,
      backgroundColor: json['backgroundColor'] ?? '#000000',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'fps': fps,
      'duration': duration,
      'backgroundColor': backgroundColor,
    };
  }

  VideoProjectSettings copyWith({
    int? width,
    int? height,
    int? fps,
    double? duration,
    String? backgroundColor,
  }) {
    return VideoProjectSettings(
      width: width ?? this.width,
      height: height ?? this.height,
      fps: fps ?? this.fps,
      duration: duration ?? this.duration,
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }
}

enum ProjectStatus { draft, editing, processing, completed, error }

class ExportInfo {
  String id;
  String format;
  String quality;
  String url;
  int size;
  DateTime createdAt;

  ExportInfo({
    required this.id,
    required this.format,
    required this.quality,
    required this.url,
    required this.size,
    required this.createdAt,
  });

  factory ExportInfo.fromJson(Map<String, dynamic> json) {
    return ExportInfo(
      id: json['id'],
      format: json['format'],
      quality: json['quality'],
      url: json['url'],
      size: json['size'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'format': format,
      'quality': quality,
      'url': url,
      'size': size,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
