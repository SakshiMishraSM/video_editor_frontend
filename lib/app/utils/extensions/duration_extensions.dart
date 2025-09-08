extension DurationExtension on num {
  Duration get milliseconds => Duration(milliseconds: toInt());
  Duration get seconds => Duration(milliseconds: (this * 1000).toInt());
  Duration get minutes => Duration(milliseconds: (this * 60000).toInt());
  Duration get hours => Duration(milliseconds: (this * 3600000).toInt());
  Duration get days => Duration(milliseconds: (this * 86400000).toInt());
}

extension DurationFormatting on Duration {
  String get formatted {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = inHours;
    final minutes = inMinutes.remainder(60);
    final seconds = inSeconds.remainder(60);
    
    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  String get shortFormat {
    if (inHours > 0) {
      return '${inHours}h ${inMinutes.remainder(60)}m';
    } else if (inMinutes > 0) {
      return '${inMinutes}m ${inSeconds.remainder(60)}s';
    } else {
      return '${inSeconds}s';
    }
  }
}
