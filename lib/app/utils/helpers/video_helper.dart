import 'package:video_player/video_player.dart';

class VideoHelper {
  static Future<VideoPlayerController> createController(String url) async {
    final controller = VideoPlayerController.network(url);
    await controller.initialize();
    return controller;
  }

  static Future<VideoPlayerController> createAssetController(String assetPath) async {
    final controller = VideoPlayerController.asset(assetPath);
    await controller.initialize();
    return controller;
  }

  static String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  static double calculateAspectRatio(int width, int height) {
    return width / height;
  }

  static bool isValidVideoUrl(String url) {
    final videoExtensions = ['.mp4', '.mov', '.avi', '.mkv', '.webm'];
    return videoExtensions.any((ext) => url.toLowerCase().endsWith(ext));
  }

  static Future<Duration?> getVideoDuration(String videoPath) async {
    try {
      final controller = VideoPlayerController.network(videoPath);
      await controller.initialize();
      final duration = controller.value.duration;
      await controller.dispose();
      return duration;
    } catch (error) {
      print('Get video duration error: $error');
      return null;
    }
  }
}
