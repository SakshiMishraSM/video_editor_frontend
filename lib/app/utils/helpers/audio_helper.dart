import 'package:audioplayers/audioplayers.dart';

class AudioHelper {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> play(String url) async {
    try {
      await _player.play(UrlSource(url));
    } catch (error) {
      print('Audio play error: $error');
    }
  }

  static Future<void> playAsset(String assetPath) async {
    try {
      await _player.play(AssetSource(assetPath));
    } catch (error) {
      print('Audio play asset error: $error');
    }
  }

  static Future<void> pause() async {
    await _player.pause();
  }

  static Future<void> resume() async {
    await _player.resume();
  }

  static Future<void> stop() async {
    await _player.stop();
  }

  static Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  static Future<void> setVolume(double volume) async {
    await _player.setVolume(volume.clamp(0.0, 1.0));
  }

  static Stream<Duration> get positionStream => _player.onPositionChanged;
  static Stream<Duration> get durationStream => _player.onDurationChanged;
  static Stream<PlayerState> get stateStream => _player.onPlayerStateChanged;

  static void dispose() {
    _player.dispose();
  }
}
