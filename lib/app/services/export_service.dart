import 'package:get/get.dart';
import 'package:nyota_video_editor_frontend/app/data/models/layer_model.dart';
import 'dart:async';
import 'dart:io';
import '../data/models/video_project_model.dart';
import '../controllers/video_editor/export_controller.dart';

class ExportService extends GetxService {
  final Map<String, StreamController<ExportProgress>> _activeExports = {};

  Future<ExportService> init() async {
    return this;
  }

  // Start video export
  Future<Map<String, dynamic>> exportVideo({
    required VideoProjectModel project,
    required ExportSettings settings,
    Function(double, String)? onProgress,
  }) async {
    try {
      final exportId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Create progress stream
      final progressController = StreamController<ExportProgress>();
      _activeExports[exportId] = progressController;

      // Listen to progress updates
      progressController.stream.listen((progress) {
        onProgress?.call(progress.percentage, progress.status);
      });

      // Start export process
      final result = await _performExport(project, settings, progressController);
      
      // Clean up
      _activeExports.remove(exportId);
      progressController.close();

      return result;
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  // Perform the actual export
  Future<Map<String, dynamic>> _performExport(
    VideoProjectModel project,
    ExportSettings settings,
    StreamController<ExportProgress> progressController,
  ) async {
    try {
      // Step 1: Prepare export data
      progressController.add(ExportProgress(0.1, 'Preparing export...'));
      await Future.delayed(Duration(seconds: 1));

      // Step 2: Process layers
      progressController.add(ExportProgress(0.3, 'Processing layers...'));
      await _processLayers(project.layers, progressController);

      // Step 3: Apply effects and filters
      progressController.add(ExportProgress(0.6, 'Applying effects...'));
      await _processEffects(project, progressController);

      // Step 4: Render video
      progressController.add(ExportProgress(0.8, 'Rendering video...'));
      final outputPath = await _renderVideo(project, settings, progressController);

      // Step 5: Finalize
      progressController.add(ExportProgress(1.0, 'Export completed!'));

      return {
        'success': true,
        'filePath': outputPath,
        'fileSize': await File(outputPath).length(),
      };
    } catch (error) {
      return {
        'success': false,
        'message': error.toString(),
      };
    }
  }

  Future<void> _processLayers(List<LayerModel> layers, StreamController<ExportProgress> progress) async {
    for (int i = 0; i < layers.length; i++) {
      final layer = layers[i];
      progress.add(ExportProgress(
        0.3 + (i / layers.length) * 0.2,
        'Processing ${layer.name}...',
      ));
      
      // Simulate layer processing
      await Future.delayed(Duration(milliseconds: 500));
    }
  }

  Future<void> _processEffects(VideoProjectModel project, StreamController<ExportProgress> progress) async {
    progress.add(ExportProgress(0.65, 'Processing effects...'));
    await Future.delayed(Duration(seconds: 1));
    
    progress.add(ExportProgress(0.75, 'Processing filters...'));
    await Future.delayed(Duration(seconds: 1));
  }

  Future<String> _renderVideo(
    VideoProjectModel project,
    ExportSettings settings,
    StreamController<ExportProgress> progress,
  ) async {
    // Simulate video rendering process
    for (double i = 0.8; i <= 1.0; i += 0.05) {
      progress.add(ExportProgress(i, 'Rendering... ${(i * 100).toInt()}%'));
      await Future.delayed(Duration(milliseconds: 200));
    }

    // Generate output path
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final outputPath = '${settings.outputPath}/${project.name}_$timestamp.${settings.format}';
    
    // In a real implementation, this would call FFmpeg or similar
    // For now, we'll create a dummy file
    final file = File(outputPath);
    await file.create(recursive: true);
    await file.writeAsString('Exported video placeholder');

    return outputPath;
  }

  // Cancel export
  void cancelExport() {
    for (final controller in _activeExports.values) {
      controller.add(ExportProgress(0.0, 'Export cancelled'));
      controller.close();
    }
    _activeExports.clear();
  }

  @override
  void onClose() {
    for (final controller in _activeExports.values) {
      controller.close();
    }
    _activeExports.clear();
    super.onClose();
  }
}

class ExportProgress {
  final double percentage;
  final String status;

  ExportProgress(this.percentage, this.status);
}
