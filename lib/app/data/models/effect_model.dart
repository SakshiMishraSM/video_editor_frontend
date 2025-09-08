class EffectModel {
  String id;
  String name;
  String category;
  String description;
  String thumbnailUrl;
  double intensity;
  Map<String, dynamic> parameters;
  String? targetLayerId;

  EffectModel({
    required this.id,
    required this.name,
    required this.category,
    this.description = '',
    this.thumbnailUrl = '',
    this.intensity = 1.0,
    this.parameters = const {},
    this.targetLayerId,
  });

  factory EffectModel.fromJson(Map<String, dynamic> json) {
    return EffectModel(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      description: json['description'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      intensity: (json['intensity'] as num?)?.toDouble() ?? 1.0,
      parameters: Map<String, dynamic>.from(json['parameters'] ?? {}),
      targetLayerId: json['targetLayerId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'intensity': intensity,
      'parameters': parameters,
      'targetLayerId': targetLayerId,
    };
  }

  EffectModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? thumbnailUrl,
    double? intensity,
    Map<String, dynamic>? parameters,
    String? targetLayerId,
  }) {
    return EffectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      intensity: intensity ?? this.intensity,
      parameters: parameters ?? this.parameters,
      targetLayerId: targetLayerId ?? this.targetLayerId,
    );
  }
}
