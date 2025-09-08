import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../../data/repositories/media_repository.dart';
import '../../utils/constants/app_constants.dart';

class MediaController extends GetxController {
  final MediaRepository _mediaRepository = Get.find<MediaRepository>();
  final ImagePicker _imagePicker = ImagePicker();
  
  RxBool isUploading = false.obs;
  RxDouble uploadProgress = 0.0.obs;
  RxString uploadStatus = ''.obs;

  // Pick and upload image
  Future<String?> pickAndUploadImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return null;

      final file = File(image.path);
      if (!_validateImageFile(file)) return null;

      return await uploadFile(file, 'image');
    } catch (error) {
      Get.snackbar('Error', 'Failed to pick image: $error');
      return null;
    }
  }

  // Pick and upload video
  Future<String?> pickAndUploadVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: Duration(seconds: AppConstants.maxVideoLength),
      );

      if (video == null) return null;

      final file = File(video.path);
      if (!_validateVideoFile(file)) return null;

      return await uploadFile(file, 'video');
    } catch (error) {
      Get.snackbar('Error', 'Failed to pick video: $error');
      return null;
    }
  }

  // Pick and upload audio
  Future<String?> pickAndUploadAudio() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return null;

      final file = File(result.files.first.path!);
      if (!_validateAudioFile(file)) return null;

      return await uploadFile(file, 'audio');
    } catch (error) {
      Get.snackbar('Error', 'Failed to pick audio: $error');
      return null;
    }
  }

  // Pick multiple files
  Future<List<String>> pickMultipleFiles() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.media,
      );

      if (result == null || result.files.isEmpty) return [];

      final uploadedUrls = <String>[];
      isUploading.value = true;

      for (int i = 0; i < result.files.length; i++) {
        final file = File(result.files[i].path!);
        final mediaType = _getMediaType(file);
        
        uploadProgress.value = i / result.files.length;
        uploadStatus.value = 'Uploading ${i + 1}/${result.files.length}';

        final url = await uploadFile(file, mediaType);
        if (url != null) {
          uploadedUrls.add(url);
        }
      }

      return uploadedUrls;
    } catch (error) {
      Get.snackbar('Error', 'Failed to upload files: $error');
      return [];
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      uploadStatus.value = '';
    }
  }

  // Upload file
  Future<String?> uploadFile(File file, String mediaType) async {
    try {
      isUploading.value = true;
      uploadStatus.value = 'Uploading ${file.path.split('/').last}...';

      final result = await _mediaRepository.uploadFile(
        file.path,
        mediaType,
        onProgress: (progress) {
          uploadProgress.value = progress;
        },
      );

      if (result['success']) {
        uploadStatus.value = 'Upload completed';
        return result['data']['url'];
      } else {
        throw Exception(result['message']);
      }
    } catch (error) {
      Get.snackbar('Error', 'Upload failed: $error');
      return null;
    } finally {
      isUploading.value = false;
      uploadProgress.value = 0.0;
      uploadStatus.value = '';
    }
  }

  // Validate files
  bool _validateImageFile(File file) {
    final extension = file.path.split('.').last.toLowerCase();
    if (!AppConstants.supportedImageFormats.contains(extension)) {
      Get.snackbar('Error', 'Unsupported image format. Supported: ${AppConstants.supportedImageFormats.join(', ')}');
      return false;
    }

    if (file.lengthSync() > AppConstants.maxFileSize) {
      Get.snackbar('Error', 'Image file is too large. Max size: ${AppConstants.maxFileSize ~/ (1024 * 1024)}MB');
      return false;
    }

    return true;
  }

  bool _validateVideoFile(File file) {
    final extension = file.path.split('.').last.toLowerCase();
    if (!AppConstants.supportedVideoFormats.contains(extension)) {
      Get.snackbar('Error', 'Unsupported video format. Supported: ${AppConstants.supportedVideoFormats.join(', ')}');
      return false;
    }

    if (file.lengthSync() > AppConstants.maxFileSize) {
      Get.snackbar('Error', 'Video file is too large. Max size: ${AppConstants.maxFileSize ~/ (1024 * 1024)}MB');
      return false;
    }

    return true;
  }

  bool _validateAudioFile(File file) {
    final extension = file.path.split('.').last.toLowerCase();
    if (!AppConstants.supportedAudioFormats.contains(extension)) {
      Get.snackbar('Error', 'Unsupported audio format. Supported: ${AppConstants.supportedAudioFormats.join(', ')}');
      return false;
    }

    if (file.lengthSync() > AppConstants.maxFileSize) {
      Get.snackbar('Error', 'Audio file is too large. Max size: ${AppConstants.maxFileSize ~/ (1024 * 1024)}MB');
      return false;
    }

    return true;
  }

  String _getMediaType(File file) {
    final extension = file.path.split('.').last.toLowerCase();
    
    if (AppConstants.supportedVideoFormats.contains(extension)) {
      return 'video';
    } else if (AppConstants.supportedImageFormats.contains(extension)) {
      return 'image';
    } else if (AppConstants.supportedAudioFormats.contains(extension)) {
      return 'audio';
    }
    
    return 'file';
  }

  // Camera capture
  Future<String?> captureFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image == null) return null;

      final file = File(image.path);
      return await uploadFile(file, 'image');
    } catch (error) {
      Get.snackbar('Error', 'Failed to capture from camera: $error');
      return null;
    }
  }

  // Record video
  Future<String?> recordVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.camera,
        maxDuration: Duration(seconds: AppConstants.maxVideoLength),
      );

      if (video == null) return null;

      final file = File(video.path);
      return await uploadFile(file, 'video');
    } catch (error) {
      Get.snackbar('Error', 'Failed to record video: $error');
      return null;
    }
  }

  // Show import dialog
  void showImportDialog() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Import Media',
              style: Get.textTheme.headlineSmall,
            ),
            SizedBox(height: 20),
            _buildImportOption(
              icon: Icons.photo_library,
              title: 'Photos & Videos',
              subtitle: 'Import from gallery',
              onTap: () {
                Get.back();
                pickMultipleFiles();
              },
            ),
            _buildImportOption(
              icon: Icons.camera_alt,
              title: 'Camera',
              subtitle: 'Take photo or record video',
              onTap: () {
                Get.back();
                _showCameraOptions();
              },
            ),
            _buildImportOption(
              icon: Icons.audiotrack,
              title: 'Audio Files',
              subtitle: 'Import music or audio',
              onTap: () {
                Get.back();
                pickAndUploadAudio();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCameraOptions() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Camera Options',
              style: Get.textTheme.headlineSmall,
            ),
            SizedBox(height: 20),
            _buildImportOption(
              icon: Icons.camera,
              title: 'Take Photo',
              subtitle: 'Capture a photo',
              onTap: () {
                Get.back();
                captureFromCamera();
              },
            ),
            _buildImportOption(
              icon: Icons.videocam,
              title: 'Record Video',
              subtitle: 'Record a video clip',
              onTap: () {
                Get.back();
                recordVideo();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}
