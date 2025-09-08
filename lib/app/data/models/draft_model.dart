import 'package:uuid/uuid.dart';

class DraftModel {
  String id;
  String userId;
  String? projectId;
  String name;
  DraftType type;
  Map<String, dynamic> data;
  String? thumbnail;
  DraftMetadata metadata;
  bool isActive;
  DateTime expiresAt;
  DateTime createdAt;
  DateTime updatedAt;

  DraftModel({
    String? id,
    required this.userId,
    this.projectId,
    required this.name,
    this.type = DraftType.manual,
    required this.data,
    this.thumbnail,
    DraftMetadata? metadata,
    this.isActive = true,
    DateTime? expiresAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) :
    id = id ?? const Uuid().v4(),
    metadata = metadata ?? DraftMetadata(),
    expiresAt = expiresAt ?? DateTime.now().add(Duration(days: 30)),
    createdAt = createdAt ?? DateTime.now(),
    updatedAt = updatedAt ?? DateTime.now();

  factory DraftModel.fromJson(Map<String, dynamic> json) {
    return DraftModel(
      id: json['_id'] ?? json['id'],
      userId: json['userId'],
      projectId: json['projectId'],
      name: json['name'],
      type: DraftType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DraftType.manual,
      ),
      data: Map<String, dynamic>.from(json['data'] ?? {}),
      thumbnail: json['thumbnail'],
      metadata: json['metadata'] != null
          ? DraftMetadata.fromJson(json['metadata'])
          : DraftMetadata(),
      isActive: json['isActive'] ?? true,
      expiresAt: DateTime.parse(json['expiresAt']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'projectId': projectId,
      'name': name,
      'type': type.name,
      'data': data,
      'thumbnail': thumbnail,
      'metadata': metadata.toJson(),
      'isActive': isActive,
      'expiresAt': expiresAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isAutoSave => type == DraftType.auto;
}

enum DraftType { auto, manual }

class DraftMetadata {
  int version;
  int? fileSize;
  double? duration;
  int? layerCount;

  DraftMetadata({
    this.version = 1,
    this.fileSize,
    this.duration,
    this.layerCount,
  });

  factory DraftMetadata.fromJson(Map<String, dynamic> json) {
    return DraftMetadata(
      version: json['version'] ?? 1,
      fileSize: json['fileSize'],
      duration: (json['duration'] as num?)?.toDouble(),
      layerCount: json['layerCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'fileSize': fileSize,
      'duration': duration,
      'layerCount': layerCount,
    };
  }
}
