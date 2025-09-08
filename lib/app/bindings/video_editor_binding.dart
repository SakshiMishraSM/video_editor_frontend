import 'package:get/get.dart';
import '../controllers/video_editor/video_editor_controller.dart';
import '../controllers/video_editor/timeline_controller.dart';
import '../controllers/video_editor/layer_controller.dart';
import '../controllers/video_editor/effects_controller.dart';
import '../controllers/video_editor/filters_controller.dart';
import '../controllers/video_editor/text_controller.dart';
import '../controllers/video_editor/audio_controller.dart';
import '../controllers/video_editor/export_controller.dart';
import '../controllers/video_editor/draft_controller.dart';
import '../controllers/common/media_controller.dart';

class VideoEditorBinding extends Bindings {
  @override
  void dependencies() {
    // Core video editor controllers
    Get.lazyPut<VideoEditorController>(() => VideoEditorController(), fenix: true);
    Get.lazyPut<TimelineController>(() => TimelineController(), fenix: true);
    Get.lazyPut<LayerController>(() => LayerController(), fenix: true);
    
    // Feature controllers
    Get.lazyPut<EffectsController>(() => EffectsController(), fenix: true);
    Get.lazyPut<FiltersController>(() => FiltersController(), fenix: true);
    Get.lazyPut<TextController>(() => TextController(), fenix: true);
    Get.lazyPut<AudioController>(() => AudioController(), fenix: true);
    Get.lazyPut<ExportController>(() => ExportController(), fenix: true);
    Get.lazyPut<DraftController>(() => DraftController(), fenix: true);
    
    // Common controllers
    Get.lazyPut<MediaController>(() => MediaController(), fenix: true);
  }
}
