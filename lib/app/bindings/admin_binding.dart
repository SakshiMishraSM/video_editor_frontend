import 'package:get/get.dart';
import '../controllers/admin/admin_controller.dart';
import '../controllers/admin/template_creator_controller.dart';
import '../controllers/admin/admin_video_editor_controller.dart';
import '../controllers/admin/template_management_controller.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminController>(() => AdminController(), fenix: true);
    Get.lazyPut<TemplateCreatorController>(() => TemplateCreatorController(), fenix: true);
    Get.lazyPut<AdminVideoEditorController>(() => AdminVideoEditorController(), fenix: true);
    Get.lazyPut<TemplateManagementController>(() => TemplateManagementController(), fenix: true);
  }
}
