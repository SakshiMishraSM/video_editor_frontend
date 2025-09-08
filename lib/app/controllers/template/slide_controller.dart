import 'package:get/get.dart';
import '../../data/models/slide_model.dart';
import '../../data/models/layer_model.dart';

class SlideController extends GetxController {
  RxList<SlideModel> slides = <SlideModel>[].obs;
  RxInt currentSlideIndex = 0.obs;
  Rx<SlideModel?> currentSlide = Rx<SlideModel?>(null);

  @override
  void onInit() {
    super.onInit();
    ever(currentSlideIndex, (_) => _updateCurrentSlide());
  }

  void _updateCurrentSlide() {
    if (slides.isNotEmpty && currentSlideIndex.value < slides.length) {
      currentSlide.value = slides[currentSlideIndex.value];
    }
  }

  void addSlide(SlideModel slide) {
    slides.add(slide);
    if (slides.length == 1) {
      currentSlideIndex.value = 0;
    }
  }

  void removeSlide(int index) {
    if (index >= 0 && index < slides.length) {
      slides.removeAt(index);
      if (currentSlideIndex.value >= slides.length && slides.isNotEmpty) {
        currentSlideIndex.value = slides.length - 1;
      }
    }
  }

  void updateSlide(int index, SlideModel slide) {
    if (index >= 0 && index < slides.length) {
      slides[index] = slide;
      _updateCurrentSlide();
    }
  }

  void setCurrentSlide(int index) {
    if (index >= 0 && index < slides.length) {
      currentSlideIndex.value = index;
    }
  }

  void duplicateSlide(int index) {
    if (index >= 0 && index < slides.length) {
      final originalSlide = slides[index];
      final duplicatedSlide = SlideModel.fromJson(originalSlide.toJson())
          .copyWith(name: '${originalSlide.name} Copy');
      slides.insert(index + 1, duplicatedSlide);
    }
  }

  void reorderSlides(int oldIndex, int newIndex) {
    final slide = slides.removeAt(oldIndex);
    slides.insert(newIndex, slide);
  }
}
