// part of 'app_pages.dart';

// abstract class Routes {
//   Routes._();
  
//   // Auth Routes
//   static const INITIAL = '/';
//   static const LOGIN = '/login';
//   static const SIGNUP = '/signup';
//   static const FORGOT_PASSWORD = '/forgot-password';
  
//   // Main App Routes
//   static const HOME = '/home';
//   static const DASHBOARD = '/dashboard';
//   static const PROJECTS = '/projects';
//   static const PROFILE = '/profile';
  
//   // Video Editor Routes
//   static const VIDEO_EDITOR = '/video-editor';
//   static const TIMELINE = '/timeline';
//   static const LAYERS_PANEL = '/layers-panel';
//   static const EFFECTS_PANEL = '/effects-panel';
//   static const FILTERS_PANEL = '/filters-panel';
//   static const TEXT_EDITOR = '/text-editor';
//   static const AUDIO_EDITOR = '/audio-editor';
//   static const EXPORT = '/export';
  
//   // Template Routes
//   static const TEMPLATE_BROWSER = '/templates';
//   static const TEMPLATE_EDITOR = '/template-editor';
//   static const TEMPLATE_PREVIEW = '/template-preview';
  
//   // Admin Routes
//   static const ADMIN_DASHBOARD = '/admin/dashboard';
//   static const ADMIN_TEMPLATES = '/admin/templates';
//   static const TEMPLATE_CREATOR = '/admin/template-creator';
//   static const TEMPLATE_MANAGEMENT = '/admin/template-management';
//   static const ANALYTICS = '/admin/analytics';
  
//   // Draft Routes
//   static const DRAFTS = '/drafts';
//   static const DRAFT_RECOVERY = '/draft-recovery';
// }
part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  
  // Authentication Routes
  static const LOGIN = _Paths.LOGIN;
  static const SIGNUP = _Paths.SIGNUP;
  static const PROFILE = _Paths.PROFILE;
  static const FORGOT_PASSWORD = _Paths.FORGOT_PASSWORD;
  static const RESET_PASSWORD = _Paths.RESET_PASSWORD;
  
  // Main App Routes
  static const HOME = _Paths.HOME;
  static const DASHBOARD = _Paths.DASHBOARD;
  static const PROJECTS = _Paths.PROJECTS;
  
  // Video Editor Routes
  static const VIDEO_EDITOR = _Paths.VIDEO_EDITOR;
  static const TIMELINE_VIEW = _Paths.TIMELINE_VIEW;
  static const LAYERS_PANEL = _Paths.LAYERS_PANEL;
  static const EFFECTS_PANEL = _Paths.EFFECTS_PANEL;
  static const FILTERS_PANEL = _Paths.FILTERS_PANEL;
  static const TEXT_EDITOR = _Paths.TEXT_EDITOR;
  static const AUDIO_EDITOR = _Paths.AUDIO_EDITOR;
  static const EXPORT_VIEW = _Paths.EXPORT_VIEW;
  
  // Template Routes
  static const TEMPLATES = _Paths.TEMPLATES;
  static const TEMPLATE_BROWSER = _Paths.TEMPLATE_BROWSER;
  static const TEMPLATE_EDITOR = _Paths.TEMPLATE_EDITOR;
  static const TEMPLATE_PREVIEW = _Paths.TEMPLATE_PREVIEW;
  static const SLIDE_EDITOR = _Paths.SLIDE_EDITOR;
  
  // Admin Routes
  static const ADMIN_DASHBOARD = _Paths.ADMIN_DASHBOARD;
  static const TEMPLATE_CREATOR = _Paths.TEMPLATE_CREATOR;
  static const ADMIN_VIDEO_EDITOR = _Paths.ADMIN_VIDEO_EDITOR;
  static const TEMPLATE_MANAGEMENT = _Paths.TEMPLATE_MANAGEMENT;
  static const ANALYTICS = _Paths.ANALYTICS;
  
  // Draft Routes
  static const DRAFTS = _Paths.DRAFTS;
  static const DRAFT_RECOVERY = _Paths.DRAFT_RECOVERY;
}

abstract class _Paths {
  _Paths._();
  
  // Authentication Paths
  static const LOGIN = '/login';
  static const SIGNUP = '/signup';
  static const PROFILE = '/profile';
  static const FORGOT_PASSWORD = '/forgot-password';
  static const RESET_PASSWORD = '/reset-password';
  
  // Main App Paths
  static const HOME = '/home';
  static const DASHBOARD = '/dashboard';
  static const PROJECTS = '/projects';
  
  // Video Editor Paths
  static const VIDEO_EDITOR = '/video-editor';
  static const TIMELINE_VIEW = '/timeline';
  static const LAYERS_PANEL = '/layers';
  static const EFFECTS_PANEL = '/effects';
  static const FILTERS_PANEL = '/filters';
  static const TEXT_EDITOR = '/text-editor';
  static const AUDIO_EDITOR = '/audio-editor';
  static const EXPORT_VIEW = '/export';
  
  // Template Paths
  static const TEMPLATES = '/templates';
  static const TEMPLATE_BROWSER = '/template-browser';
  static const TEMPLATE_EDITOR = '/template-editor';
  static const TEMPLATE_PREVIEW = '/template-preview';
  static const SLIDE_EDITOR = '/slide-editor';
  
  // Admin Paths
  static const ADMIN_DASHBOARD = '/admin/dashboard';
  static const TEMPLATE_CREATOR = '/admin/template-creator';
  static const ADMIN_VIDEO_EDITOR = '/admin/video-editor';
  static const TEMPLATE_MANAGEMENT = '/admin/template-management';
  static const ANALYTICS = '/admin/analytics';
  
  // Draft Paths
  static const DRAFTS = '/drafts';
  static const DRAFT_RECOVERY = '/draft-recovery';
}
