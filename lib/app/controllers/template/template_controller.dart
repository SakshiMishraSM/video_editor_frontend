import 'package:get/get.dart';
import '../../data/models/template_model.dart';
import '../../data/repositories/template_repository.dart';

class TemplateController extends GetxController {
  final TemplateRepository _templateRepository = Get.find<TemplateRepository>();
  
  // Observables
  RxList<TemplateModel> templates = <TemplateModel>[].obs;
  RxList<TemplateModel> filteredTemplates = <TemplateModel>[].obs;
  RxList<String> categories = <String>[].obs;
  RxBool isLoading = false.obs;
  RxString selectedCategory = 'all'.obs;
  RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadTemplates();
    loadCategories();
  }

  Future<void> loadTemplates() async {
    try {
      isLoading.value = true;
      final result = await _templateRepository.getTemplates();
      
      if (result['success']) {
        templates.assignAll(
          (result['data']['templates'] as List)
            .map((json) => TemplateModel.fromJson(json))
            .toList()
        );
        _applyFilters();
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to load templates: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategories() async {
    try {
      final result = await _templateRepository.getCategories();
      
      if (result['success']) {
        categories.assignAll(['all']);
        categories.addAll(
          (result['data']['categories'] as List)
            .map((cat) => cat['name'] as String)
            .toList()
        );
      }
    } catch (error) {
      print('Failed to load categories: $error');
    }
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = templates.where((template) {
      final matchesCategory = selectedCategory.value == 'all' || 
                             template.category == selectedCategory.value;
      
      final matchesSearch = searchQuery.value.isEmpty ||
                           template.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                           template.description.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                           template.tags.any((tag) => tag.toLowerCase().contains(searchQuery.value.toLowerCase()));
      
      return matchesCategory && matchesSearch;
    }).toList();

    filteredTemplates.assignAll(filtered);
  }

  Future<void> useTemplate(String templateId) async {
    try {
      isLoading.value = true;
      await _templateRepository.useTemplate(templateId);
      
      // Navigate to video editor with template
      Get.toNamed('/video-editor', arguments: {'templateId': templateId});
    } catch (error) {
      Get.snackbar('Error', 'Failed to use template: $error');
    } finally {
      isLoading.value = false;
    }
  }

  void refreshTemplates() {
    loadTemplates();
  }
}
