class TimelineModel {
  double totalDuration;
  double currentPosition;
  double zoom;
  List<TimelineTrackModel> tracks;
  bool isPlaying;

  TimelineModel({
    this.totalDuration = 0.0,
    this.currentPosition = 0.0,
    this.zoom = 1.0,
    this.tracks = const [],
    this.isPlaying = false,
  });

  factory TimelineModel.fromJson(Map<String, dynamic> json) {
    return TimelineModel(
      totalDuration: (json['totalDuration'] as num?)?.toDouble() ?? 0.0,
      currentPosition: (json['currentPosition'] as num?)?.toDouble() ?? 0.0,
      zoom: (json['zoom'] as num?)?.toDouble() ?? 1.0,
      tracks: json['tracks'] != null
          ? (json['tracks'] as List).map((t) => TimelineTrackModel.fromJson(t)).toList()
          : [],
      isPlaying: json['isPlaying'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalDuration': totalDuration,
      'currentPosition': currentPosition,
      'zoom': zoom,
      'tracks': tracks.map((t) => t.toJson()).toList(),
      'isPlaying': isPlaying,
    };
  }
}

class TimelineTrackModel {
  String id;
  String name;
  TrackType type;
  double height;
  bool locked;
  bool muted;
  bool visible;

  TimelineTrackModel({
    required this.id,
    required this.name,
    required this.type,
    this.height = 40.0,
    this.locked = false,
    this.muted = false,
    this.visible = true,
  });

  factory TimelineTrackModel.fromJson(Map<String, dynamic> json) {
    return TimelineTrackModel(
      id: json['id'],
      name: json['name'],
      type: TrackType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TrackType.video,
      ),
      height: (json['height'] as num?)?.toDouble() ?? 40.0,
      locked: json['locked'] ?? false,
      muted: json['muted'] ?? false,
      visible: json['visible'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'height': height,
      'locked': locked,
      'muted': muted,
      'visible': visible,
    };
  }
}

enum TrackType { video, audio, text, effect }
