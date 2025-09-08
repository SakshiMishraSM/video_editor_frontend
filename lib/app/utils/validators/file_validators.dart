class FileValidators {
  static const List<String> _videoExtensions = [
    'mp4', 'mov', 'avi', 'mkv', 'webm', 'flv', 'wmv', '3gp'
  ];

  static const List<String> _imageExtensions = [
    'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'svg'
  ];

  static const List<String> _audioExtensions = [
    'mp3', 'wav', 'aac', 'ogg', 'flac', 'm4a', 'wma'
  ];

  static bool isVideoFile(String fileName) {
    final extension = _getExtension(fileName);
    return _videoExtensions.contains(extension);
  }

  static bool isImageFile(String fileName) {
    final extension = _getExtension(fileName);
    return _imageExtensions.contains(extension);
  }

  static bool isAudioFile(String fileName) {
    final extension = _getExtension(fileName);
    return _audioExtensions.contains(extension);
  }

  static bool isValidFileSize(int fileSize, int maxSizeInMB) {
    final maxSizeInBytes = maxSizeInMB * 1024 * 1024;
    return fileSize <= maxSizeInBytes;
  }

  static String? validateVideoFile(String fileName, int fileSize) {
    if (!isVideoFile(fileName)) {
      return 'Please select a valid video file';
    }
    if (!isValidFileSize(fileSize, 500)) { // 500MB limit
      return 'Video file size must be less than 500MB';
    }
    return null;
  }

  static String? validateImageFile(String fileName, int fileSize) {
    if (!isImageFile(fileName)) {
      return 'Please select a valid image file';
    }
    if (!isValidFileSize(fileSize, 10)) { // 10MB limit
      return 'Image file size must be less than 10MB';
    }
    return null;
  }

  static String? validateAudioFile(String fileName, int fileSize) {
    if (!isAudioFile(fileName)) {
      return 'Please select a valid audio file';
    }
    if (!isValidFileSize(fileSize, 50)) { // 50MB limit
      return 'Audio file size must be less than 50MB';
    }
    return null;
  }

  static String _getExtension(String fileName) {
    return fileName.split('.').last.toLowerCase();
  }

  static String getFileType(String fileName) {
    if (isVideoFile(fileName)) return 'video';
    if (isImageFile(fileName)) return 'image';
    if (isAudioFile(fileName)) return 'audio';
    return 'unknown';
  }
}
