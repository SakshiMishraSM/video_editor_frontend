import 'dart:math';

import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../data/models/audio_model.dart';
import '../../data/repositories/media_repository.dart';

class AudioController extends GetxController {
  final MediaRepository _mediaRepository = Get.find<MediaRepository>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Current audio
  Rx<AudioModel?> currentAudio = Rx<AudioModel?>(null);

  // Playback state
  RxBool isPlaying = false.obs;
  RxDouble currentPosition = 0.0.obs;
  RxDouble totalDuration = 0.0.obs;
  RxDouble progress = 0.0.obs;

  // Audio controls
  RxDouble volume = 1.0.obs;
  RxDouble speed = 1.0.obs;
  RxDouble pitch = 1.0.obs;
  RxBool loop = false.obs;

  // Trim controls
  RxDouble trimStart = 0.0.obs;
  RxDouble trimEnd = 0.0.obs;

  // Fade controls
  RxDouble fadeInDuration = 0.0.obs;
  RxDouble fadeOutDuration = 0.0.obs;

  // Effects
  RxBool hasEcho = false.obs;
  RxBool hasReverb = false.obs;

  @override
  void onInit() {
    super.onInit();
    _setupAudioPlayer();
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }

  void _setupAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      isPlaying.value = state == PlayerState.playing;
    });

    _audioPlayer.onPositionChanged.listen((position) {
      currentPosition.value = position.inMilliseconds / 1000.0;
      if (totalDuration.value > 0) {
        progress.value = currentPosition.value / totalDuration.value;
      }
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      totalDuration.value = duration.inMilliseconds / 1000.0;
      if (trimEnd.value == 0.0) {
        trimEnd.value = totalDuration.value;
      }
    });
  }

  // Audio loading
  Future<void> loadAudio(AudioModel audio) async {
    try {
      currentAudio.value = audio;
      await _audioPlayer.setSourceUrl(audio.url);
      
      // Reset trim values
      trimStart.value = audio.startTime;
      trimEnd.value = audio.endTime > 0 ? audio.endTime : audio.duration;
      
      // Apply volume
      await _audioPlayer.setVolume(audio.volume);
    } catch (error) {
      Get.snackbar('Error', 'Failed to load audio: $error');
    }
  }

  // Playback controls
  Future<void> play() async {
    try {
      // Seek to trim start if needed
      if (currentPosition.value < trimStart.value || currentPosition.value > trimEnd.value) {
        await seek(trimStart.value);
      }
      await _audioPlayer.resume();
    } catch (error) {
      Get.snackbar('Error', 'Failed to play audio: $error');
    }
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    currentPosition.value = 0.0;
    progress.value = 0.0;
  }

  Future<void> seek(double seconds) async {
    final position = Duration(milliseconds: (seconds * 1000).round());
    await _audioPlayer.seek(position);
  }

  // Volume control
  Future<void> setVolume(double vol) async {
    volume.value = vol.clamp(0.0, 2.0);
    await _audioPlayer.setVolume(volume.value);
    _updateCurrentAudio();
  }

  // Speed and pitch control
  Future<void> setSpeed(double speedValue) async {
    speed.value = speedValue.clamp(0.25, 4.0);
    await _audioPlayer.setPlaybackRate(speed.value);
    _updateCurrentAudio();
  }

  Future<void> setPitch(double pitchValue) async {
    pitch.value = pitchValue.clamp(0.5, 2.0);
    // Note: AudioPlayer doesn't support pitch directly
    // This would need a more advanced audio library
    _updateCurrentAudio();
  }

  // Trim controls
  void setTrimStart(double start) {
    trimStart.value = start.clamp(0.0, trimEnd.value - 0.1);
    _updateCurrentAudio();
  }

  void setTrimEnd(double end) {
    final maxEnd = currentAudio.value?.duration ?? totalDuration.value;
    trimEnd.value = end.clamp(trimStart.value + 0.1, maxEnd);
    _updateCurrentAudio();
  }

  void resetTrim() {
    trimStart.value = 0.0;
    trimEnd.value = totalDuration.value;
    _updateCurrentAudio();
  }

  Future<void> applyTrim() async {
    if (currentAudio.value == null) return;
    
    try {
      // This would typically involve server-side audio processing
      final result = await _mediaRepository.trimAudio(
        currentAudio.value!.url,
        trimStart.value,
        trimEnd.value,
      );
      
      if (result['success']) {
        final newAudio = currentAudio.value!.copyWith(
          url: result['data']['url'],
          startTime: trimStart.value,
          endTime: trimEnd.value,
          duration: trimEnd.value - trimStart.value,
        );
        
        await loadAudio(newAudio);
        Get.snackbar('Success', 'Audio trimmed successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to trim audio: $error');
    }
  }

  // Fade controls
  void setFadeIn(double duration) {
    fadeInDuration.value = duration.clamp(0.0, 10.0);
    _updateCurrentAudio();
  }

  void setFadeOut(double duration) {
    fadeOutDuration.value = duration.clamp(0.0, 10.0);
    _updateCurrentAudio();
  }

  // Effects
  void toggleEcho(bool enabled) {
    hasEcho.value = enabled;
    _updateCurrentAudio();
  }

  void toggleReverb(bool enabled) {
    hasReverb.value = enabled;
    _updateCurrentAudio();
  }

  // Import audio
  Future<void> importAudio() async {
    try {
      // This would open file picker and import audio
      Get.snackbar('Import Audio', 'Opening file picker...');
      // Implementation depends on your file picking logic
    } catch (error) {
      Get.snackbar('Error', 'Failed to import audio: $error');
    }
  }

  // Update current audio model with changes
  void _updateCurrentAudio() {
    if (currentAudio.value != null) {
      currentAudio.value = currentAudio.value!.copyWith(
        volume: volume.value,
        startTime: trimStart.value,
        endTime: trimEnd.value,
        fadeIn: fadeInDuration.value > 0
            ? AudioFade(duration: fadeInDuration.value, type: FadeType.linear)
            : null,
        fadeOut: fadeOutDuration.value > 0
            ? AudioFade(duration: fadeOutDuration.value, type: FadeType.linear)
            : null,
      );
    }
  }

  // Waveform generation (mock implementation)
  List<double> generateWaveformData() {
    // This would typically be generated from actual audio analysis
    final random = Get.find<Random>();
    return List.generate(100, (index) => random.nextDouble());
  }
}

// Extension for Random if not available
extension AudioControllerRandom on AudioController {
  static final _random = DateTime.now().millisecondsSinceEpoch;
}
