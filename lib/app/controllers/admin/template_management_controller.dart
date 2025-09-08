import 'package:get/get.dart';
import '../../data/models/template_model.dart';
import '../../data/repositories/template_repository.dart';

class TemplateManagementController extends GetxController {
  final TemplateRepository _templateRepository = Get.find<TemplateRepository>();

  // Templates
  RxList<TemplateModel> templates = <TemplateModel>[].obs;
  RxList<TemplateModel> filteredTemplates = <TemplateModel>[].obs;
  
  // Categories
  RxList<String> categories = <String>[].obs;
  RxString selectedCategory = 'all'.obs;
  
  // Search and filter
  RxString searchQuery = ''.obs;
  RxString sortBy = 'name'.obs;
  RxBool sortAscending = true.obs;
  
  // Loading states
  RxBool isLoading = false.obs;
  RxBool isDeleting = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTemplates();
    loadCategories();
  }

  Future<void> loadTemplates() async {
    try {
      isLoading.value = true;
      
      final result = await _templateRepository.getAllTemplates();
      if (result['success']) {
        templates.assignAll(
          (result['data'] as List)
              .map((templateData) => TemplateModel.fromJson(templateData))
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
          (result['data'] as List)
              .map((category) => category['name'] as String)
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

  void setSortBy(String sortField) {
    if (sortBy.value == sortField) {
      sortAscending.value = !sortAscending.value;
    } else {
      sortBy.value = sortField;
      sortAscending.value = true;
    }
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = templates.where((template) {
      final matchesCategory = selectedCategory.value == 'all' || 
                             template.category == selectedCategory.value;
      
      final matchesSearch = searchQuery.value.isEmpty ||
                           template.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
                           template.description.toLowerCase().contains(searchQuery.value.toLowerCase());
      
      return matchesCategory && matchesSearch;
    }).toList();

    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      
      switch (sortBy.value) {
        case 'name':
          comparison = a.name.compareTo(b.name);
          break;
        case 'category':
          comparison = a.category.compareTo(b.category);
          break;
        case 'created':
          comparison = a.createdAt.compareTo(b.createdAt);
          break;
        case 'usage':
          comparison = (a.usage.downloads).compareTo(b.usage.downloads);
          break;
        default:
          comparison = a.name.compareTo(b.name);
      }
      
      return sortAscending.value ? comparison : -comparison;
    });

    filteredTemplates.assignAll(filtered);
  }

  Future<void> deleteTemplate(String templateId) async {
    try {
      isDeleting.value = true;
      
      final result = await _templateRepository.deleteTemplate(templateId);
      if (result['success']) {
        templates.removeWhere((template) => template.id == templateId);
        _applyFilters();
        Get.snackbar('Success', 'Template deleted successfully');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to delete template: $error');
    } finally {
      isDeleting.value = false;
    }
  }

  Future<void> toggleTemplateStatus(String templateId, bool isPublic) async {
    try {
      final result = await _templateRepository.updateTemplate(templateId, {
        'isPublic': isPublic,
      });
      
      if (result['success']) {
        final templateIndex = templates.indexWhere((t) => t.id == templateId);
        if (templateIndex >= 0) {
          templates[templateIndex] = templates[templateIndex].copyWith(
            isPublic: isPublic,
          );
        }
        _applyFilters();
        Get.snackbar('Success', 'Template status updated');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to update template status: $error');
    }
  }

  Future<void> featuredTemplate(String templateId, bool isFeatured) async {
    try {
      final result = await _templateRepository.updateTemplate(templateId, {
        'isFeatured': isFeatured,
      });
      
      if (result['success']) {
        final templateIndex = templates.indexWhere((t) => t.id == templateId);
        if (templateIndex >= 0) {
          templates[templateIndex] = templates[templateIndex].copyWith(
            isFeatured: isFeatured,
          );
        }
        _applyFilters();
        Get.snackbar('Success', 'Template featured status updated');
      }
    } catch (error) {
      Get.snackbar('Error', 'Failed to update featured status: $error');
    }
  }

  void refreshTemplates() {
    loadTemplates();
  }
}
