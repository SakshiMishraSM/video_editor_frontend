import 'package:get/get.dart';
import '../../data/repositories/media_repository.dart';

class UploadController extends GetxController {
  final MediaRepository _mediaRepository = Get.find<MediaRepository>();
  
  RxBool isUploading = false.obs;
  RxDouble uploadProgress = 0.0.obs;
  RxString uploadStatus = ''.obs;
  RxList<Map<String, dynamic>> uploadQueue = <Map<String, dynamic>>[].obs;

  Future<String?> uploadFile(String filePath, String mediaType) async {
    try {
      isUploading.value = true;
      uploadStatus.value = 'Uploading...';
      
      final result = await _mediaRepository.uploadFile(
        filePath,
        mediaType,
        onProgress: (progress) {
          uploadProgress.value = progress;
          uploadStatus.value = 'Uploading... ${(progress * 100).toInt()}%';
        },
      );
      
      if (result['success']) {
        uploadStatus.value = 'Upload completed';
        return result['data']['url'];
      } else {
        uploadStatus.value = 'Upload failed';
        return null;
      }
    } catch (error) {
      uploadStatus.value = 'Upload failed: $error';
      return null;
    } finally {
      isUploading.value = false;
    }
  }

  Future<List<String>> uploadMultipleFiles(List<String> filePaths) async {
    List<String> uploadedUrls = [];
    
    for (int i = 0; i < filePaths.length; i++) {
      final filePath = filePaths[i];
      uploadStatus.value = 'Uploading ${i + 1} of ${filePaths.length}...';
      
      final url = await uploadFile(filePath, 'auto');
      if (url != null) {
        uploadedUrls.add(url);
      }
    }
    
    return uploadedUrls;
  }

  void addToQueue(String filePath, String mediaType) {
    uploadQueue.add({
      'filePath': filePath,
      'mediaType': mediaType,
      'status': 'queued',
    });
  }

  Future<void> processQueue() async {
    for (var item in uploadQueue) {
      if (item['status'] == 'queued') {
        item['status'] = 'uploading';
        final url = await uploadFile(item['filePath'], item['mediaType']);
        item['status'] = url != null ? 'completed' : 'failed';
        item['url'] = url;
      }
    }
  }

  void clearQueue() {
    uploadQueue.clear();
  }
}
