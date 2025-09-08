class FilterModel {
  String id;
  String name;
  String category;
  String description;
  String thumbnailUrl;
  double intensity;
  String? lutUrl;
  Map<String, double> adjustments;
  String? targetLayerId;

  FilterModel({
    required this.id,
    required this.name,
    required this.category,
    this.description = '',
    this.thumbnailUrl = '',
    this.intensity = 1.0,
    this.lutUrl,
    this.adjustments = const {},
    this.targetLayerId,
  });

  factory FilterModel.fromJson(Map<String, dynamic> json) {
    return FilterModel(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      description: json['description'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      intensity: (json['intensity'] as num?)?.toDouble() ?? 1.0,
      lutUrl: json['lutUrl'],
      adjustments: Map<String, double>.from(
        (json['adjustments'] ?? {}).map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        ),
      ),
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
      'lutUrl': lutUrl,
      'adjustments': adjustments,
      'targetLayerId': targetLayerId,
    };
  }

  FilterModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? thumbnailUrl,
    double? intensity,
    String? lutUrl,
    Map<String, double>? adjustments,
    String? targetLayerId,
  }) {
    return FilterModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      intensity: intensity ?? this.intensity,
      lutUrl: lutUrl ?? this.lutUrl,
      adjustments: adjustments ?? this.adjustments,
      targetLayerId: targetLayerId ?? this.targetLayerId,
    );
  }
}
