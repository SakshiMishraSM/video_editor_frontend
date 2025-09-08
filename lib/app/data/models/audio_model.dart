class AudioModel {
  String id;
  String name;
  String url;
  double duration;
  int sampleRate;
  int channels;
  int bitrate;
  AudioFormat format;
  AudioMetadata metadata;
  List<AudioEffect> effects;
  double volume;
  double startTime;
  double endTime;
  bool loop;
  AudioFade? fadeIn;
  AudioFade? fadeOut;

  AudioModel({
    required this.id,
    required this.name,
    required this.url,
    this.duration = 0.0,
    this.sampleRate = 44100,
    this.channels = 2,
    this.bitrate = 128,
    this.format = AudioFormat.mp3,
    AudioMetadata? metadata,
    this.effects = const [],
    this.volume = 1.0,
    this.startTime = 0.0,
    double? endTime,
    this.loop = false,
    this.fadeIn,
    this.fadeOut,
  }) : 
    metadata = metadata ?? AudioMetadata(),
    endTime = endTime ?? duration;

  factory AudioModel.fromJson(Map<String, dynamic> json) {
    return AudioModel(
      id: json['id'],
      name: json['name'],
      url: json['url'],
      duration: (json['duration'] as num?)?.toDouble() ?? 0.0,
      sampleRate: json['sampleRate'] ?? 44100,
      channels: json['channels'] ?? 2,
      bitrate: json['bitrate'] ?? 128,
      format: AudioFormat.values.firstWhere(
        (e) => e.name == json['format'],
        orElse: () => AudioFormat.mp3,
      ),
      metadata: json['metadata'] != null
        ? AudioMetadata.fromJson(json['metadata'])
        : AudioMetadata(),
      effects: json['effects'] != null
        ? (json['effects'] as List).map((e) => AudioEffect.fromJson(e)).toList()
        : [],
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      startTime: (json['startTime'] as num?)?.toDouble() ?? 0.0,
      endTime: (json['endTime'] as num?)?.toDouble() ?? 0.0,
      loop: json['loop'] ?? false,
      fadeIn: json['fadeIn'] != null 
        ? AudioFade.fromJson(json['fadeIn']) 
        : null,
      fadeOut: json['fadeOut'] != null 
        ? AudioFade.fromJson(json['fadeOut']) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'duration': duration,
      'sampleRate': sampleRate,
      'channels': channels,
      'bitrate': bitrate,
      'format': format.name,
      'metadata': metadata.toJson(),
      'effects': effects.map((e) => e.toJson()).toList(),
      'volume': volume,
      'startTime': startTime,
      'endTime': endTime,
      'loop': loop,
      'fadeIn': fadeIn?.toJson(),
      'fadeOut': fadeOut?.toJson(),
    };
  }

  AudioModel copyWith({
    String? id,
    String? name,
    String? url,
    double? duration,
    int? sampleRate,
    int? channels,
    int? bitrate,
    AudioFormat? format,
    AudioMetadata? metadata,
    List<AudioEffect>? effects,
    double? volume,
    double? startTime,
    double? endTime,
    bool? loop,
    AudioFade? fadeIn,
    AudioFade? fadeOut,
  }) {
    return AudioModel(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      duration: duration ?? this.duration,
      sampleRate: sampleRate ?? this.sampleRate,
      channels: channels ?? this.channels,
      bitrate: bitrate ?? this.bitrate,
      format: format ?? this.format,
      metadata: metadata ?? this.metadata,
      effects: effects ?? this.effects,
      volume: volume ?? this.volume,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      loop: loop ?? this.loop,
      fadeIn: fadeIn ?? this.fadeIn,
      fadeOut: fadeOut ?? this.fadeOut,
    );
  }

  String get formattedDuration {
    final minutes = (duration / 60).floor();
    final seconds = (duration % 60).floor();
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }

  double get actualDuration => endTime - startTime;
}

enum AudioFormat { mp3, wav, aac, ogg, m4a, flac }

class AudioMetadata {
  String? title;
  String? artist;
  String? album;
  String? genre;
  int? year;
  String? artwork;

  AudioMetadata({
    this.title,
    this.artist,
    this.album,
    this.genre,
    this.year,
    this.artwork,
  });

  factory AudioMetadata.fromJson(Map<String, dynamic> json) {
    return AudioMetadata(
      title: json['title'],
      artist: json['artist'],
      album: json['album'],
      genre: json['genre'],
      year: json['year'],
      artwork: json['artwork'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'artist': artist,
      'album': album,
      'genre': genre,
      'year': year,
      'artwork': artwork,
    };
  }
}

class AudioEffect {
  String id;
  String type;
  String name;
  Map<String, double> parameters;
  bool enabled;

  AudioEffect({
    required this.id,
    required this.type,
    required this.name,
    this.parameters = const {},
    this.enabled = true,
  });

  factory AudioEffect.fromJson(Map<String, dynamic> json) {
    return AudioEffect(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      parameters: Map<String, double>.from(
        (json['parameters'] ?? {}).map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        ),
      ),
      enabled: json['enabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'parameters': parameters,
      'enabled': enabled,
    };
  }
}

class AudioFade {
  double duration;
  FadeType type;

  AudioFade({
    required this.duration,
    this.type = FadeType.linear,
  });

  factory AudioFade.fromJson(Map<String, dynamic> json) {
    return AudioFade(
      duration: (json['duration'] as num).toDouble(),
      type: FadeType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => FadeType.linear,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'duration': duration,
      'type': type.name,
    };
  }
}

enum FadeType { linear, exponential, logarithmic }
