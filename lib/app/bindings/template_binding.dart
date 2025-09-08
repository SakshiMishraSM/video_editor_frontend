import 'package:get/get.dart';
import '../controllers/template/template_controller.dart';
import '../controllers/template/slide_controller.dart';
import '../controllers/template/template_preview_controller.dart';
import '../data/repositories/template_repository.dart';

class TemplateBinding extends Bindings {
  @override
  void dependencies() {
    // Repository
    Get.lazyPut<TemplateRepository>(() => TemplateRepository());
    
    // Controllers
    Get.lazyPut<TemplateController>(() => TemplateController());
    Get.lazyPut<SlideController>(() => SlideController());
    Get.lazyPut<TemplatePreviewController>(() => TemplatePreviewController());
  }
}
