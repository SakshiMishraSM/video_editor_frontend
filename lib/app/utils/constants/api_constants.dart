class ApiConstants {
  static const String baseUrl = 'http://localhost:5000/api';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  
  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String verifyEmail = '/auth/verify';
  
  // Video endpoints
  static const String videos = '/videos';
  static const String createProject = '/videos';
  static const String updateProject = '/videos';
  
  // Template endpoints
  static const String templates = '/templates';
  static const String templateCategories = '/templates/categories';
  
  // Admin endpoints
  static const String adminDashboard = '/admin/dashboard';
  static const String adminTemplates = '/admin/templates';
  
  // Media endpoints
  static const String uploadMedia = '/media/upload';
  static const String uploadMultipleMedia = '/media/upload-multiple';
  static const String mediaLibrary = '/media/library';
  
  // Export endpoints
  static const String exports = '/exports';
  
  // Draft endpoints
  static const String drafts = '/drafts';
}
