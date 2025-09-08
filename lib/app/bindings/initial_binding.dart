// import 'package:get/get.dart';
// import '../controllers/auth/auth_controller.dart';
// import '../controllers/common/navigation_controller.dart';
// import '../data/providers/api_provider.dart';
// import '../data/repositories/auth_repository.dart';
// import '../services/notification_service.dart';

// class InitialBinding extends Bindings {
//   @override
//   void dependencies() {
//     // Core services
//     Get.lazyPut<ApiProvider>(() => ApiProvider(), fenix: true);
//     Get.lazyPut<NotificationService>(() => NotificationService(), fenix: true);
    
//     // Repositories
//     Get.lazyPut<AuthRepository>(() => AuthRepository(), fenix: true);
    
//     // Controllers
//     Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
//     Get.lazyPut<NavigationController>(() => NavigationController(), fenix: true);
//   }
// }
import 'package:get/get.dart';

// Providers
import '../data/providers/api_provider.dart';
import '../data/providers/local_storage_provider.dart';
import '../data/providers/file_provider.dart';

// Repositories
import '../data/repositories/auth_repository.dart';
import '../data/repositories/video_repository.dart';
import '../data/repositories/template_repository.dart';
import '../data/repositories/media_repository.dart';
import '../data/repositories/draft_repository.dart';

// Services
import '../services/video_processing_service.dart';
import '../services/template_service.dart';
import '../services/export_service.dart';
import '../services/notification_service.dart';
import '../services/analytics_service.dart';

// Controllers
import '../controllers/auth/auth_controller.dart';
import '../controllers/common/media_controller.dart';
import '../controllers/common/navigation_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core Providers (Permanent)
    Get.put<LocalStorageProvider>(LocalStorageProvider(), permanent: true);
    Get.put<FileProvider>(FileProvider(), permanent: true);
    Get.put<ApiProvider>(ApiProvider(), permanent: true);

    // Services (Permanent)
    Get.put<VideoProcessingService>(VideoProcessingService(), permanent: true);
    Get.put<TemplateService>(TemplateService(), permanent: true);
    Get.put<ExportService>(ExportService(), permanent: true);
    Get.put<NotificationService>(NotificationService(), permanent: true);
    Get.put<AnalyticsService>(AnalyticsService(), permanent: true);

    // Repositories (Lazy)
    Get.lazyPut<AuthRepository>(() => AuthRepository());
    Get.lazyPut<VideoRepository>(() => VideoRepository());
    Get.lazyPut<TemplateRepository>(() => TemplateRepository());
    Get.lazyPut<MediaRepository>(() => MediaRepository());
    Get.lazyPut<DraftRepository>(() => DraftRepository());

    // Controllers (Lazy)
    Get.lazyPut<AuthController>(() => AuthController());
    Get.lazyPut<MediaController>(() => MediaController());
    Get.lazyPut<NavigationController>(() => NavigationController());
  }
}
