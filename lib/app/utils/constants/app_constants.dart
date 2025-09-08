// class AppConstants {
//   static const String appName = 'Video Editor Pro';
//   static const String appVersion = '1.0.0';
  
//   // API
//   static const String baseUrl = 'http://localhost:5000/api';
//   static const int connectTimeout = 30000;
//   static const int receiveTimeout = 30000;
  
//   // Storage
//   static const String tokenKey = 'auth_token';
//   static const String userKey = 'user_data';
//   static const String draftsKey = 'drafts';
//   static const String settingsKey = 'app_settings';
  
//   // Video Settings
//   static const int maxVideoLength = 300; // 5 minutes
//   static const int maxFileSize = 100 * 1024 * 1024; // 100MB
//   static const List<String> supportedVideoFormats = [
//     'mp4', 'mov', 'avi', 'webm', 'mkv'
//   ];
//   static const List<String> supportedImageFormats = [
//     'jpg', 'jpeg', 'png', 'gif', 'webp'
//   ];
//   static const List<String> supportedAudioFormats = [
//     'mp3', 'wav', 'aac', 'ogg', 'm4a'
//   ];
  
//   // Timeline
//   static const double timelineHeight = 200;
//   static const double trackHeight = 40;
//   static const double minZoom = 0.1;
//   static const double maxZoom = 10.0;
  
//   // Canvas
//   static const double canvasAspectRatio = 16 / 9;
//   static const double canvasMinWidth = 300;
//   static const double canvasMaxWidth = 1920;
  
//   // Animation
//   static const Duration fastAnimation = Duration(milliseconds: 200);
//   static const Duration mediumAnimation = Duration(milliseconds: 300);
//   static const Duration slowAnimation = Duration(milliseconds: 500);
  
//   // Breakpoints for responsive design
//   static const double mobileBreakpoint = 600;
//   static const double tabletBreakpoint = 900;
//   static const double desktopBreakpoint = 1200;
  
//   // Grid
//   static const int mobileGridColumns = 2;
//   static const int tabletGridColumns = 3;
//   static const int desktopGridColumns = 4;
// }



class AppConstants {
  static const String appName = 'Nyota Video Editor';
  static const String appVersion = '1.0.0';
  static const String fontFamily = 'Roboto';
  
  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String settingsKey = 'app_settings';
  static const String draftsKey = 'user_drafts';
  
  // File limits
  static const int maxFileSize = 100 * 1024 * 1024; // 100MB
  static const int maxVideoLength = 300; // 5 minutes in seconds
  static const int maxImageSize = 10 * 1024 * 1024; // 10MB
  static const int maxAudioSize = 20 * 1024 * 1024; // 20MB
  
  // Supported formats
  static const List<String> supportedVideoFormats = [
    'mp4', 'avi', 'mov', 'mkv', 'wmv', 'flv', 'webm'
  ];
  
  static const List<String> supportedImageFormats = [
    'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'
  ];
  
  static const List<String> supportedAudioFormats = [
    'mp3', 'wav', 'aac', 'ogg', 'm4a', 'flac'
  ];
  
  // Canvas settings
  static const double canvasAspectRatio = 16 / 9;
  static const int canvasWidth = 1920;
  static const int canvasHeight = 1080;
  static const int canvasFps = 30;
  
  // Timeline settings
  static const double minZoom = 0.1;
  static const double maxZoom = 5.0;
  static const double defaultZoom = 1.0;
  static const int pixelsPerSecond = 100;
  
  // Export settings
  static const List<String> exportQualities = [
    '480p', '720p', '1080p', '4K'
  ];
  
  static const List<String> exportFormats = [
    'mp4', 'avi', 'mov', 'webm'
  ];
  
  // Animation durations
  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;
  
  // Template categories
  static const List<String> templateCategories = [
    'social-media',
    'marketing',
    'education', 
    'business',
    'entertainment',
    'wedding',
    'birthday',
    'holiday',
    'promotional',
    'intro',
    'outro',
    'logo-reveal',
  ];
  
  // Text fonts
  static const List<String> availableFonts = [
    'Roboto',
    'Open Sans',
    'Lato',
    'Montserrat',
    'Oswald',
    'Source Sans Pro',
    'Slabo 27px',
    'Raleway',
    'PT Sans',
    'Merriweather',
  ];
  
  // Effects categories
  static const List<String> effectCategories = [
    'glitch',
    'blur', 
    'retro',
    'particles',
    'ripple',
    'color',
    'distortion'
  ];
  
  // Filter categories
  static const List<String> filterCategories = [
    'cinematic',
    'vintage',
    'temperature',
    'blackwhite', 
    'creative',
    'instagram',
    'nature',
    'portrait'
  ];
  
  // Error messages
  static const String networkErrorMessage = 'Network connection failed';
  static const String serverErrorMessage = 'Server error occurred';
  static const String unknownErrorMessage = 'An unknown error occurred';
  static const String fileNotFoundMessage = 'File not found';
  static const String invalidFileMessage = 'Invalid file format';
  static const String fileTooLargeMessage = 'File size too large';
  
  // Success messages
  static const String loginSuccessMessage = 'Login successful';
  static const String signupSuccessMessage = 'Account created successfully';
  static const String saveSuccessMessage = 'Saved successfully';
  static const String exportSuccessMessage = 'Export completed successfully';
  static const String uploadSuccessMessage = 'Upload completed successfully';
}
