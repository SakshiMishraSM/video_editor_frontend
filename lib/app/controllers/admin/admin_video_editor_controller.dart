import 'package:get/get.dart';
import '../../data/models/video_project_model.dart';
import '../../data/repositories/video_repository.dart';

class AdminVideoEditorController extends GetxController {
  final VideoRepository _videoRepository = Get.find<VideoRepository>();
  
  RxList<VideoProjectModel> projects = <VideoProjectModel>[].obs;
  RxBool isLoading = false.obs;
  RxString searchQuery = ''.obs;
  RxString sortBy = 'createdAt'.obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      isLoading.value = true;
      final result = await _videoRepository.getProjects();
      if (result['success']) {
        projects.assignAll(
          (result['data'] as List)
              .map((data) => VideoProjectModel.fromJson(data))
              .toList()
        );
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to load projects: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      final result = await _videoRepository.deleteProject(projectId);
      if (result['success']) {
        projects.removeWhere((project) => project.id == projectId);
        Get.snackbar('Success', 'Project deleted successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to delete project: $error');
    }
  }

  void searchProjects(String query) {
    searchQuery.value = query;
    // Implement search filtering
  }

  void sortProjects(String sortField) {
    sortBy.value = sortField;
    // Implement sorting logic
  }
}
