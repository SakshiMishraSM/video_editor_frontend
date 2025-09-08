// import 'package:get/get.dart';

// import '../bindings/initial_binding.dart';
// import '../bindings/video_editor_binding.dart';
// import '../bindings/template_binding.dart';
// import '../bindings/admin_binding.dart';

// import '../modules/auth/views/login_view.dart';
// import '../modules/auth/views/signup_view.dart';
// import '../modules/auth/views/profile_view.dart';

// import '../modules/home/views/home_view.dart';
// import '../modules/home/views/dashboard_view.dart';
// import '../modules/home/views/projects_view.dart';

// import '../modules/video_editor/views/video_editor_view.dart';
// import '../modules/video_editor/views/timeline_view.dart';
// import '../modules/video_editor/views/layers_panel_view.dart';
// import '../modules/video_editor/views/effects_panel_view.dart';
// import '../modules/video_editor/views/filters_panel_view.dart';
// import '../modules/video_editor/views/text_editor_view.dart';
// import '../modules/video_editor/views/audio_editor_view.dart';
// import '../modules/video_editor/views/export_view.dart';

// import '../modules/template/views/template_browser_view.dart';
// import '../modules/template/views/template_editor_view.dart';
// import '../modules/template/views/template_preview_view.dart';

// import '../modules/admin/views/admin_dashboard_view.dart';
// import '../modules/admin/views/template_creator_view.dart';
// import '../modules/admin/views/template_management_view.dart';
// import '../modules/admin/views/analytics_view.dart';

// import '../modules/drafts/views/drafts_view.dart';
// import '../modules/drafts/views/draft_recovery_view.dart';

// part 'app_routes.dart';

// class AppPages {
//   AppPages._();

//   static const INITIAL = Routes.HOME;

//   static final routes = [
//     // Auth Routes
//     GetPage(
//       name: Routes.LOGIN,
//       page: () => LoginView(),
//       binding: InitialBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.SIGNUP,
//       page: () => SignupView(),
//       binding: InitialBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.PROFILE,
//       page: () => ProfileView(),
//       binding: InitialBinding(),
//       transition: Transition.rightToLeft,
//     ),
    
//     // Main App Routes
//     GetPage(
//       name: Routes.HOME,
//       page: () => HomeView(),
//       binding: InitialBinding(),
//       transition: Transition.fadeIn,
//     ),
//     GetPage(
//       name: Routes.DASHBOARD,
//       page: () => DashboardView(),
//       binding: InitialBinding(),
//       transition: Transition.fadeIn,
//     ),
//     GetPage(
//       name: Routes.PROJECTS,
//       page: () => ProjectsView(),
//       binding: InitialBinding(),
//       transition: Transition.rightToLeft,
//     ),
    
//     // Video Editor Routes
//     GetPage(
//       name: Routes.VIDEO_EDITOR,
//       page: () => VideoEditorView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.fadeIn,
//       transitionDuration: Duration(milliseconds: 500),
//     ),
//     GetPage(
//       name: Routes.TIMELINE,
//       page: () => TimelineView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.LAYERS_PANEL,
//       page: () => LayersPanelView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.EFFECTS_PANEL,
//       page: () => EffectsPanelView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.FILTERS_PANEL,
//       page: () => FiltersPanelView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.TEXT_EDITOR,
//       page: () => TextEditorView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.AUDIO_EDITOR,
//       page: () => AudioEditorView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.EXPORT,
//       page: () => ExportView(),
//       binding: VideoEditorBinding(),
//       transition: Transition.rightToLeft,
//     ),
    
//     // Template Routes
//     GetPage(
//       name: Routes.TEMPLATE_BROWSER,
//       page: () => TemplateBrowserView(),
//       binding: TemplateBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.TEMPLATE_EDITOR,
//       page: () => TemplateEditorView(),
//       binding: TemplateBinding(),
//       transition: Transition.fadeIn,
//     ),
//     GetPage(
//       name: Routes.TEMPLATE_PREVIEW,
//       page: () => TemplatePreviewView(),
//       binding: TemplateBinding(),
//       transition: Transition.rightToLeft,
//     ),
    
//     // Admin Routes
//     GetPage(
//       name: Routes.ADMIN_DASHBOARD,
//       page: () => AdminDashboardView(),
//       binding: AdminBinding(),
//       transition: Transition.fadeIn,
//     ),
//     GetPage(
//       name: Routes.TEMPLATE_CREATOR,
//       page: () => TemplateCreatorView(),
//       binding: AdminBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.TEMPLATE_MANAGEMENT,
//       page: () => TemplateManagementView(),
//       binding: AdminBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.ANALYTICS,
//       page: () => AnalyticsView(),
//       binding: AdminBinding(),
//       transition: Transition.rightToLeft,
//     ),
    
//     // Draft Routes
//     GetPage(
//       name: Routes.DRAFTS,
//       page: () => DraftsView(),
//       binding: InitialBinding(),
//       transition: Transition.rightToLeft,
//     ),
//     GetPage(
//       name: Routes.DRAFT_RECOVERY,
//       page: () => DraftRecoveryView(),
//       binding: InitialBinding(),
//       transition: Transition.rightToLeft,
//     ),
//   ];
// }


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/controllers/auth/auth_controller.dart';

import '../bindings/initial_binding.dart';
import '../bindings/video_editor_binding.dart';
import '../bindings/template_binding.dart';
import '../bindings/admin_binding.dart';

// Auth
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/signup_view.dart';
import '../modules/auth/views/profile_view.dart';

// Home
import '../modules/home/views/home_view.dart';
import '../modules/home/views/dashboard_view.dart';
import '../modules/home/views/projects_view.dart';

// Video Editor
import '../modules/video_editor/views/video_editor_view.dart';
import '../modules/video_editor/views/timeline_view.dart';
import '../modules/video_editor/views/layers_panel_view.dart';
import '../modules/video_editor/views/effects_panel_view.dart';
import '../modules/video_editor/views/filters_panel_view.dart';
import '../modules/video_editor/views/text_editor_view.dart';
import '../modules/video_editor/views/audio_editor_view.dart';
import '../modules/video_editor/views/export_view.dart';

// Template
import '../modules/template/views/template_browser_view.dart';
import '../modules/template/views/template_editor_view.dart';
import '../modules/template/views/slide_editor_view.dart';
import '../modules/template/views/template_preview_view.dart';

// Admin
import '../modules/admin/views/admin_dashboard_view.dart';
import '../modules/admin/views/template_creator_view.dart';
import '../modules/admin/views/admin_video_editor_view.dart';
import '../modules/admin/views/template_management_view.dart';
import '../modules/admin/views/analytics_view.dart';

// Drafts
import '../modules/drafts/views/drafts_view.dart';
import '../modules/drafts/views/draft_recovery_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LOGIN;

  static final routes = [
    // Authentication Routes
    GetPage(
      name: _Paths.LOGIN,
      page: () => LoginView(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: _Paths.SIGNUP,
      page: () => SignupView(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => ProfileView(),
      binding: InitialBinding(),
    ),

    // Main App Routes
    GetPage(
      name: _Paths.HOME,
      page: () => HomeView(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: _Paths.DASHBOARD,
      page: () => DashboardView(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: _Paths.PROJECTS,
      page: () => ProjectsView(),
      binding: InitialBinding(),
    ),

    // Video Editor Routes
    GetPage(
      name: _Paths.VIDEO_EDITOR,
      page: () => VideoEditorView(),
      binding: VideoEditorBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: _Paths.TIMELINE_VIEW,
      page: () => TimelineView(),
      binding: VideoEditorBinding(),
    ),
    GetPage(
      name: _Paths.LAYERS_PANEL,
      page: () => LayersPanelView(),
      binding: VideoEditorBinding(),
    ),
    GetPage(
      name: _Paths.EFFECTS_PANEL,
      page: () => EffectsPanelView(),
      binding: VideoEditorBinding(),
    ),
    GetPage(
      name: _Paths.FILTERS_PANEL,
      page: () => FiltersPanelView(),
      binding: VideoEditorBinding(),
    ),
    GetPage(
      name: _Paths.TEXT_EDITOR,
      page: () => TextEditorView(),
      binding: VideoEditorBinding(),
    ),
    GetPage(
      name: _Paths.AUDIO_EDITOR,
      page: () => AudioEditorView(),
      binding: VideoEditorBinding(),
    ),
    GetPage(
      name: _Paths.EXPORT_VIEW,
      page: () => ExportView(),
      binding: VideoEditorBinding(),
    ),

    // Template Routes
    GetPage(
      name: _Paths.TEMPLATES,
      page: () => TemplateBrowserView(),
      binding: TemplateBinding(),
    ),
    GetPage(
      name: _Paths.TEMPLATE_BROWSER,
      page: () => TemplateBrowserView(),
      binding: TemplateBinding(),
    ),
    GetPage(
      name: _Paths.TEMPLATE_EDITOR,
      page: () => TemplateEditorView(),
      binding: TemplateBinding(),
    ),
    GetPage(
      name: _Paths.TEMPLATE_PREVIEW,
      page: () => TemplatePreviewView(),
      binding: TemplateBinding(),
    ),
    GetPage(
      name: _Paths.SLIDE_EDITOR,
      page: () => SlideEditorView(),
      binding: TemplateBinding(),
    ),

    // Admin Routes
    GetPage(
      name: _Paths.ADMIN_DASHBOARD,
      page: () => AdminDashboardView(),
      binding: AdminBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: _Paths.TEMPLATE_CREATOR,
      page: () => TemplateCreatorView(),
      binding: AdminBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: _Paths.ADMIN_VIDEO_EDITOR,
      page: () => AdminVideoEditorView(),
      binding: AdminBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: _Paths.TEMPLATE_MANAGEMENT,
      page: () => TemplateManagementView(),
      binding: AdminBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: _Paths.ANALYTICS,
      page: () => AnalyticsView(),
      binding: AdminBinding(),
      middlewares: [AdminMiddleware()],
    ),

    // Draft Routes
    GetPage(
      name: _Paths.DRAFTS,
      page: () => DraftsView(),
      binding: InitialBinding(),
    ),
    GetPage(
      name: _Paths.DRAFT_RECOVERY,
      page: () => DraftRecoveryView(),
      binding: InitialBinding(),
    ),
  ];
}

// Admin Middleware
class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    
    if (!authController.isLoggedIn.value) {
      return RouteSettings(name: Routes.LOGIN);
    }
    
    if (!authController.isAdmin) {
      return RouteSettings(name: Routes.HOME);
    }
    
    return null;
  }
}
