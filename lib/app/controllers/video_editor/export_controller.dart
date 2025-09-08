import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../../data/models/video_project_model.dart';
import '../../data/repositories/video_repository.dart';
import '../../services/export_service.dart';
import '../../utils/constants/app_constants.dart';

class ExportController extends GetxController {
  final ExportService _exportService = Get.find<ExportService>();
  final VideoRepository _videoRepository = Get.find<VideoRepository>();

  // Export options
  RxString selectedQuality = '1080p'.obs;
  RxString selectedFormat = 'mp4'.obs;
  RxInt selectedFrameRate = 30.obs;
  RxString selectedCodec = 'h264'.obs;

  // Export state
  RxBool isExporting = false.obs;
  RxDouble exportProgress = 0.0.obs;
  RxString exportStatus = 'Ready to export'.obs;
  RxString exportedFilePath = ''.obs;

  // Project data
  Rx<VideoProjectModel?> currentProject = Rx<VideoProjectModel?>(null);

  @override
  void onInit() {
    super.onInit();
    _loadDefaultSettings();
  }

  void _loadDefaultSettings() {
    selectedQuality.value = '1080p';
    selectedFormat.value = 'mp4';
    selectedFrameRate.value = 30;
    selectedCodec.value = 'h264';
  }

  Future<void> startExport(VideoProjectModel project) async {
    if (isExporting.value) return;

    try {
      isExporting.value = true;
      exportProgress.value = 0.0;
      exportStatus.value = 'Starting export...';
      currentProject.value = project;

      final exportSettings = ExportSettings(
        quality: selectedQuality.value,
        format: selectedFormat.value,
        frameRate: selectedFrameRate.value,
        codec: selectedCodec.value,
        outputPath: await _generateOutputPath(project.name),
      );

      final result = await _exportService.exportVideo(
        project: project,
        settings: exportSettings,
        onProgress: (progress, status) {
          exportProgress.value = progress;
          exportStatus.value = status;
        },
      );

      if (result['success']) {
        exportedFilePath.value = result['filePath'];
        exportStatus.value = 'Export completed successfully!';
        _showExportCompleteDialog();
      } else {
        throw Exception(result['message']);
      }
    } catch (error) {
      exportStatus.value = 'Export failed: $error';
      Get.snackbar('Export Failed', error.toString());
    } finally {
      isExporting.value = false;
    }
  }

  Future<String> _generateOutputPath(String projectName) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${projectName}_$timestamp.${selectedFormat.value}';
    return '/storage/emulated/0/Movies/$fileName'; // Android path
  }

  void _showExportCompleteDialog() {
    Get.dialog(
      AlertDialog(
        title: Text('Export Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 64),
            SizedBox(height: 16),
            Text('Your video has been exported successfully!'),
            SizedBox(height: 8),
            Text('Location: ${exportedFilePath.value}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              shareVideo();
            },
            child: Text('Share'),
          ),
        ],
      ),
    );
  }

  void shareVideo() {
    if (exportedFilePath.value.isNotEmpty) {
      // Implement share functionality
      Get.snackbar('Share', 'Opening share dialog...');
    }
  }

  void cancelExport() {
    if (isExporting.value) {
      _exportService.cancelExport();
      isExporting.value = false;
      exportStatus.value = 'Export cancelled';
    }
  }

  List<String> get availableQualities => AppConstants.exportQualities;
  List<String> get availableFormats => AppConstants.exportFormats;
  List<int> get availableFrameRates => [24, 30, 60];
}

class ExportSettings {
  final String quality;
  final String format;
  final int frameRate;
  final String codec;
  final String outputPath;

  ExportSettings({
    required this.quality,
    required this.format,
    required this.frameRate,
    required this.codec,
    required this.outputPath,
  });
}
