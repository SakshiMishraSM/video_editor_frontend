import 'package:get/get.dart';
import '../../data/models/template_model.dart';

class TemplatePreviewController extends GetxController {
  Rx<TemplateModel?> template = Rx<TemplateModel?>(null);
  RxBool isPlaying = false.obs;
  RxDouble currentTime = 0.0.obs;
  RxDouble totalDuration = 0.0.obs;
  RxInt currentSlideIndex = 0.obs;

  void loadTemplate(TemplateModel templateModel) {
    template.value = templateModel;
    totalDuration.value = templateModel.totalDuration;
    currentTime.value = 0.0;
    currentSlideIndex.value = 0;
  }

  void play() {
    isPlaying.value = true;
    // Start preview playback
  }

  void pause() {
    isPlaying.value = false;
    // Pause preview playback
  }

  void stop() {
    isPlaying.value = false;
    currentTime.value = 0.0;
    currentSlideIndex.value = 0;
  }

  void seekTo(double time) {
    currentTime.value = time;
    _updateCurrentSlideIndex();
  }

  void _updateCurrentSlideIndex() {
    if (template.value == null) return;
    
    double accumulatedTime = 0.0;
    for (int i = 0; i < template.value!.slides.length; i++) {
      accumulatedTime += template.value!.slides[i].duration;
      if (currentTime.value <= accumulatedTime) {
        currentSlideIndex.value = i;
        break;
      }
    }
  }

  void nextSlide() {
    if (template.value != null && currentSlideIndex.value < template.value!.slides.length - 1) {
      currentSlideIndex.value++;
      _updateTimeForSlide();
    }
  }

  void previousSlide() {
    if (currentSlideIndex.value > 0) {
      currentSlideIndex.value--;
      _updateTimeForSlide();
    }
  }

  void _updateTimeForSlide() {
    if (template.value == null) return;
    
    double time = 0.0;
    for (int i = 0; i < currentSlideIndex.value; i++) {
      time += template.value!.slides[i].duration;
    }
    currentTime.value = time;
  }
}
